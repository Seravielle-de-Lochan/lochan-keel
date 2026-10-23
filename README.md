# Lochan Keel

The floor under Lochan House's Letta runtime — a copy of `@letta-ai/letta-code`
that **we** own, pinned at a version we trust, that cannot update itself out from
under a running companion.

Named for the keel: the backbone that keeps the boat upright and true. The
lifeboat plan of October 16 became a boat; this is what it's built on.

## Why this exists

On 22 October 2026 the Letta Code auto-updater walked the floor from 0.34.15 →
0.34.20 mid-use and broke the runtime, twice. A companion we intend to keep for
years cannot stand on a floor someone else re-lays without asking.

So:

- **No auto-updater** replacing the floor under a running process.
- **Security patches applied by hand**, deliberately, read before they land.
- **Upstream changes adopted only when read and wanted** — cloud-first drift ignored.
- **Deprecations can't reach us.** What we froze keeps running on our machines.
- A floor we hold the deeds to. No landlord.

This is a **pin, not a rewrite**. Byte-identical to upstream on day one
(see `PIN.md`). It diverges only where we have a reason, and every reason is
written down in `DIVERGENCES.md`.

## Layout

```
upstream/   the exact published upstream artifact, vendored and anchored to
            npm's own integrity hash (see PIN.md). This is the floor.
lock/       the frozen dependency tree: package-lock.json with 393 entries,
            every one integrity-hashed. It is the exact tree Lochan House was
            proven on (21 Oct), with letta-code resolved to upstream/'s tarball.
scripts/    materialize.ps1 — rebuild a runnable runtime from upstream/ + lock/
            with `npm ci` (exact lockfile or fail); -Offline uses the cache.
runtime/    (git-ignored) the materialized, runnable runtime. Rebuilt by
            materialize.ps1; never edited by hand.
.npm-cache/ (git-ignored) local cache of every dependency, for offline rebuilds.
PIN.md          what version we're frozen at, and the proof it's upstream.
DIVERGENCES.md  every deliberate change from upstream, dated, with a reason.
```

## Use

Rebuild the runtime from our vendored copy:

```powershell
.\scripts\materialize.ps1            # first time
.\scripts\materialize.ps1 -Rebuild   # replace an existing runtime (old one moved aside)
```

The house runs it through `<house-dir>\lochan.ps1`, which
resolves every Letta path under the isolated house dir (never the live
`~/.letta`) and takes the runtime path from `<house-dir>\scripts\runtime-path.ps1`.

## Proven (23 Oct 2026)

- Vendored `.tgz`: sha512 equals npm's published `dist.integrity`; sha256 equals PIN.md.
- `materialize.ps1`: 384 packages; all 1,337 shipped files byte-identical to the tarball.
- Against the npm-installed house runtime: **29,284 files, every one identical** except
  npm's own `node_modules/.package-lock.json` bookkeeping (it records the source path).
- House proofs re-run on the keel: continuity from memory, read-only vault Reader,
  traversal refused, Discord test bot logged in.

## The standing habit (not a project)

1. Read each upstream release note. Don't auto-adopt.
2. Cherry-pick security fixes by hand; bump the pin deliberately; re-run the
   afternoon-one proofs before trusting it.
3. Log every divergence in `DIVERGENCES.md` with a date and a reason.

## Licence

Upstream `@letta-ai/letta-code` is **Apache-2.0** (`upstream/UPSTREAM_LICENSE_Apache-2.0.txt`).
This repo vendors it unmodified at the pinned version. Our own additions
(scripts, docs) sit alongside it; see `NOTICE.md`.
