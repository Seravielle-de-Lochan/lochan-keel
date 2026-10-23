# Divergences from upstream

Lochan Keel is byte-identical to upstream `@letta-ai/letta-code` at the pinned
version (see `PIN.md`). Every deliberate departure from upstream behaviour is
recorded here — a date, what changed, and why. If it isn't written down, it
didn't happen on purpose.

Scripts and docs in this repo (`README.md`, `PIN.md`, `scripts/`, this file) are
*ours*, built around the upstream artifact; they are not divergences from it.
A divergence is a change to the vendored runtime's own behaviour.

## Entries

| date | area | change | reason |
|---|---|---|---|
| 2026-10-23 | — | none | day one: pure pin of upstream 0.34.15 |

<!--
Template for a real entry:

### 2026-MM-DD — <short title>
- **Change:** what, exactly, in which file/behaviour.
- **Reason:** why we needed it (e.g. CVE-XXXX fix cherry-picked; a cloud-only
  default that doesn't suit a self-hosted house).
- **Upstream status:** is it also upstream (a backport), or ours alone?
- **Proofs re-run:** which afternoon-one checks were repeated after.
-->
