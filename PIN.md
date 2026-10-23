# Pin

The floor is frozen here. Nothing moves it but a deliberate, documented bump.

## Current pin

| field | value |
|---|---|
| package | `@letta-ai/letta-code` |
| version | **0.34.15** |
| anchored | 2026-10-23 (by Wright) |
| licence | Apache-2.0 |

## Why 0.34.15

It is the version the afternoon-one rehearsal proved on the house machine (21 Oct 2026):
continuity from the export, encrypted snapshot + restore, and the Discord shadow
test all passed on it. The next versions were not chosen — the auto-updater
forced 0.34.15 → 0.34.20 on 22 Oct and broke the runtime twice. We freeze the
proven floor and move only on purpose.

## Proof it is upstream, unmodified

The vendored artifact is the exact file npm publishes for 0.34.15. Verified by
npm's own published integrity hash at pack time:

| field | value |
|---|---|
| vendored file | `upstream/letta-ai-letta-code-0.34.15.tgz` |
| npm integrity (sha512) | `sha512-pSPxSzUwaupvUgBO3v1iCR1kRleEN/v4rYF0WtvxcYpBihk+v0TRUhTUsIxHSe+lnL0mxeVZlEXEDIAOi1FiRA==` |
| npm shasum (sha1) | `d73df4d1e4fb51cc4e853dc3a23ba99942bd4075` |
| our sha256 of the .tgz | `1d1b5449de08d92a3e50ce6b46dd9e28074e2c5ecc7924971bf6248e1ec6c8b9` |
| file count | 1337 |
| unpacked size | 32,899,183 bytes |

To re-verify at any time:

```powershell
# npm's published integrity for this version must equal the sha512 above
npm view @letta-ai/letta-code@0.34.15 dist.integrity
# our local copy must still match the sha256 above
Get-FileHash .\upstream\letta-ai-letta-code-0.34.15.tgz -Algorithm SHA256
```

## Dependencies: frozen by lockfile (done 23 Oct)

`lock/package-lock.json` pins all 393 entries of the tree with integrity hashes;
`materialize.ps1` runs `npm ci`, which installs exactly that or fails, and npm
verifies every byte. Letta Code itself resolves to `upstream/`'s tarball.
Residual risk: the registry could *withdraw* a dependency. Mitigation: the local
`.npm-cache/` (`materialize.ps1 -Offline`) and the house's encrypted snapshots.

How we got here, so nobody repeats it: `npm install <tarball>` ignores the
package's own `npm-shrinkwrap.json` for a file spec and resolves fresh, newer
versions; `npm ci` inside the package refuses that shrinkwrap (production-only,
out of sync with devDependencies). So the lock is the house's proven tree.

## Known gap (layer two, not yet done)

- build from GitHub **source** and prove the build reproduces this artifact.
  That is the "built by us" step; reproducible JS builds are not guaranteed, so
  it gets its own careful pass. Until then, "ours" means *owned and pinned*, not
  *compiled by us*.

## Bump log

| date | from | to | reason | proofs re-run? |
|---|---|---|---|---|
| 2026-10-23 | — | 0.34.15 | initial anchor (proven floor) | afternoon-one (prior) |
