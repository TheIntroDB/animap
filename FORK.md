# Sync upstream

This is a fork of [cplieger/animap](https://github.com/cplieger/animap) that
TheIntroDB uses as the data source for anime ID resolution. The mapping itself
is upstream's work; this fork adds no data of its own and changes none.

## What is kept in step, and how

**The published data release — by a workflow in this repository.**
`.github/workflows/sync-upstream.yml` runs daily and mirrors every upstream
release newer than the newest one here: it downloads upstream's assets, checks
them against the `animap.json.sha256` sidecar *and* the sha256 digest GitHub
recorded for the asset, and re-creates the release under the same tag with the
same bytes. The reason for re-creating rather than linking is `mapread`: the
reader refuses a release that a workflow did not create in the repository it is
pointed at, so a consumer cannot fetch upstream's asset URL directly. Walking
the list newest-first and stopping at the first tag already mirrored here means a
skipped or failed run is repaired by the next one instead of losing that release
for good.

**The code on `main` — by the `code` job in the same workflow, when the
repository has a `SYNC_TOKEN` secret; otherwise by `.github/scripts/sync-code.sh`
run from outside.** Either way it merges `upstream/main` into `main` and pushes,
never rebasing, so every upstream commit stays here under its own authorship and
`git log` in this fork is a superset of upstream's.

**Not upstream's `publish.yaml` — disabled here.** That workflow builds and
publishes a release from an export it downloads from `cplieger/animap-source`,
a private repository, authenticated with upstream's `ANIMAP_EXPORT_TOKEN`
secret. Neither the repository nor the secret is available to this fork, so
every run ended at `set ANIMAP_EXPORT_TOKEN to a token that reads
cplieger/animap-source releases` — and a daily failure mail that says nothing
about this fork's data, which `sync-upstream.yml` keeps current by mirroring.
It is disabled as a repository setting, like `ci.yaml` below:
`gh workflow disable publish.yaml -R TheIntroDB/animap`. Mirroring, not
building, is what this fork does with a release; the two must not both claim a
`v*` tag.

The token is the obstacle. A `GITHUB_TOKEN` may not create or update anything
under `.github/workflows/` ("refusing to allow a GitHub App to create or update
workflow ... without `workflows` permission"), and upstream edits its own
workflows regularly, so a merge-and-push with the default token fails exactly on
the pushes that matter. Deploy keys are disabled on this repository. The
remaining credential is a token with `workflows` write, held either as the
`SYNC_TOKEN` secret — a fine-grained PAT with **Contents: read and write** and
**Workflows: read and write** on this repository — or outside this repository,
where `sync-code.sh` uses it. Without that secret the `code` job posts a notice
naming this file and leaves `main` alone; with it, the code follows upstream
automatically.

The release job never depends on the code job. Releases are what consumers read;
the code is what makes this repository a legible fork of upstream.

## The diff against upstream

Three additions and nothing else:

- `.github/workflows/sync-upstream.yml` and `.github/workflows/workflow-audit.yml`
- `.github/scripts/sync-code.sh`
- this file

Upstream's own files are never edited, `NOTICE` included. That is what makes the
merge in `sync-code.sh` clean: our paths and upstream's do not overlap, so a
merge has no text to conflict on. An earlier revision of this fork rewrote two
lines of `NOTICE` to name itself; upstream regenerates `NOTICE` on dependency
bumps, so that edit produced a conflict on every such bump, and it existed only
to satisfy an upstream check that cannot pass here (below). Provenance is stated
in this file and appended to every mirrored release instead.

## Upstream's CI cannot pass here

Upstream's `ci.yaml` and `notice-audit` refuse any repository that is not
cplieger/animap: the audit regenerates `NOTICE` from the repository it runs in
and rejects the result, and a policy job checks the owner name. No edit makes
them pass, so both are disabled as repository settings —
`gh workflow disable ci.yaml -R TheIntroDB/animap` — and `workflow-audit.yml`
gates the workflows this fork actually owns (actionlint, plus zizmor with
`--no-online-audits`).

## Licence and attribution

Nothing in this fork relaxes upstream's terms. `LICENSE`, `LICENSE-DATA`,
`THIRD_PARTY_NOTICES.md`, `NOTICE` and `mapread/NOTICE` are upstream's, byte for
byte, and are edited nowhere. The mapping is ODbL 1.0 with its contents under
DbCL 1.0; the ids it carries belong to their own databases under their own
terms, as `NOTICE` sets out. Every mirrored release carries upstream's release
notes verbatim, which include that notice, followed by one line saying which
upstream release it came from and that the files are byte-identical.

Anything that consumes this fork must keep the notice with the data.
