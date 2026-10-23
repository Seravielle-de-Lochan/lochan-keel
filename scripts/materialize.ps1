# materialize.ps1 - rebuild a runnable Letta Code runtime from Lochan Keel's
# vendored artifact and frozen lockfile.
#
#   .\scripts\materialize.ps1                 # -> .\runtime (refuses if it exists)
#   .\scripts\materialize.ps1 -Rebuild        # move the old runtime aside first
#   .\scripts\materialize.ps1 -Offline        # dependencies from the local cache only
#
# 1. The vendored .tgz must match the sha256 in PIN.md, or nothing happens.
# 2. lock\package.json + lock\package-lock.json are copied into runtime\ and
#    `npm ci` installs EXACTLY that lockfile or fails. The lockfile is the tree
#    the house has been proven on since 21 Oct (393 entries, every one with an
#    integrity hash), with one change: @letta-ai/letta-code resolves to our own
#    upstream\ tarball (same sha512 as npm's). npm checks every byte.
#    The registry could still withdraw a dependency - hence the local cache
#    (.npm-cache\), which -Offline installs from.
# 3. Every file Letta shipped must be byte-identical after install.
#
# Not used, and why (23 Oct): `npm install <tarball>` ignores the package's
# npm-shrinkwrap.json for a file spec and resolves fresh, newer versions;
# `npm ci` inside the package refuses its shrinkwrap (production-only, out of
# sync with devDependencies). Both caught by diffing against the house.
# Uses npm.cmd, not npm: PowerShell's npm.ps1 shim fails where script
# execution is disabled (admin shell on Windows).

param([switch]$Rebuild, [switch]$Offline)

$ErrorActionPreference = 'Stop'
$keel    = Split-Path $PSScriptRoot -Parent
$tgz     = Join-Path $keel 'upstream\letta-ai-letta-code-0.34.15.tgz'
$pinned  = '1d1b5449de08d92a3e50ce6b46dd9e28074e2c5ecc7924971bf6248e1ec6c8b9'   # PIN.md
$runtime = Join-Path $keel 'runtime'
$pkg     = Join-Path $runtime 'node_modules\@letta-ai\letta-code'
$cache   = Join-Path $keel '.npm-cache'
$tar     = Join-Path $env:SystemRoot 'System32\tar.exe'

$have = (Get-FileHash $tgz -Algorithm SHA256).Hash.ToLower()
if ($have -ne $pinned) { throw "Vendored artifact does not match PIN.md (have $have). Refusing." }
Write-Host "Pin OK: $have"

if (Test-Path $runtime) {
  if (-not $Rebuild) { throw "$runtime exists. Use -Rebuild to move it aside and rebuild." }
  $aside = "$runtime.prev-$(Get-Date -Format yyyyMMdd-HHmmss)"
  Move-Item $runtime $aside
  Write-Host "Old runtime moved to $aside"
}
New-Item -ItemType Directory -Force $runtime | Out-Null
Copy-Item (Join-Path $keel 'lock\package.json'), (Join-Path $keel 'lock\package-lock.json') $runtime

$npmArgs = @('ci', '--no-fund', '--no-audit', '--cache', $cache)
if ($Offline) { $npmArgs += '--offline' }
Push-Location $runtime
try { & npm.cmd @npmArgs; if ($LASTEXITCODE -ne 0) { throw "npm ci failed ($LASTEXITCODE) - lockfile drift or missing package" } }
finally { Pop-Location }

# Every file Letta shipped (outside its nested node_modules) must match the tarball.
$tmp = Join-Path ([IO.Path]::GetTempPath()) "keel-verify-$PID"
New-Item -ItemType Directory -Force $tmp | Out-Null
try {
  & $tar -xzf $tgz -C $tmp --strip-components 1
  $bad = 0; $n = 0
  foreach ($f in Get-ChildItem $tmp -Recurse -File -Force) {
    $rel = $f.FullName.Substring($tmp.Length + 1); $n++
    $mine = Join-Path $pkg $rel
    if (-not (Test-Path -LiteralPath $mine) -or (Get-FileHash -LiteralPath $mine -Algorithm SHA256).Hash -ne (Get-FileHash -LiteralPath $f.FullName -Algorithm SHA256).Hash) {
      Write-Warning "differs from tarball: $rel"; $bad++
    }
  }
  if ($bad) { throw "$bad of $n shipped files differ from the vendored tarball. Refusing to trust this runtime." }
} finally { Remove-Item -Recurse -Force $tmp }

$node = (& node --version).Trim()
$npmV = (& npm.cmd --version).Trim()
$ver  = (& node (Join-Path $pkg 'letta.js') --version).Trim()
@(
  "materialized: $(Get-Date -Format s)"
  "from:         upstream\letta-ai-letta-code-0.34.15.tgz (sha256 $pinned)"
  "method:       npm ci against lock\package-lock.json (house-proven tree, letta-code from our tarball)"
  "shipped:      $n files byte-identical to the tarball after install"
  "reports:      $ver"
  "node:         $node   npm: $npmV"
  "offline:      $([bool]$Offline)"
) | Set-Content (Join-Path $runtime 'MATERIALIZED.txt') -Encoding ascii
Write-Host "Materialized: $ver  (node $node)"
