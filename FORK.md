# Sync upstream

This is a fork of [cplieger/animap](https://github.com/cplieger/animap) that
TheIntroDB uses as the data source for anime ID resolution. The mapping itself
is upstream's work; this fork adds no data of its own and changes none.

Two things are kept in step with upstream:

- **The code on `main`** — merged from `upstream/main`, never rebased, so this
  fork stays a superset of upstream and every upstream commit is still there
  under its own authorship.
- **The published data release** — the newest upstream release is re-created
  here with byte-identical files, because the reader
  (`github.com/cplieger/animap/mapread`) refuses a release that a workflow did
  not create in the repository it is pointed at. The files are downloaded from
  upstream, checked against the `.sha256` sidecar and the release record's
  digest, and then uploaded by this repository's workflow, so the provenance
  check passes against this fork.

Only the newest release is mirrored. Older ones are never deleted, and a
release already mirrored here is never rewritten.

## Licence and attribution

Nothing in this fork relaxes upstream's terms. `LICENSE`, `LICENSE-DATA`,
`THIRD_PARTY_NOTICES.md` and every word of `NOTICE` are upstream's and are
edited nowhere. Two lines of `NOTICE` are the fork's, because upstream's own
CI generates that file from the repository it runs in and refuses anything
else: line 3 names this fork's URL rather than upstream's, and the licence
paragraph opens with one sentence saying where it was mirrored from. The
copyright line above them is untouched (`Copyright <year> cplieger`), so the
attribution is upstream's and the extra sentence only adds a pointer to it.
`mapread/NOTICE` is a byte-identical copy, as upstream's audit requires of a
nested module. The mapping is ODbL 1.0 with its contents under DbCL 1.0; the
ids it carries belong to their own databases under their own terms, as
`NOTICE` sets out. The release notes mirrored from upstream carry that notice
forward verbatim, with a line naming the upstream release they came from.

Anything that consumes this fork must keep the notice with the data.

## If the sync goes red

A merge conflict means upstream changed a file this fork also touches. Nothing
is lost: the next run retries, and the fix is to merge upstream by hand and
push. A release that is missing here while it exists upstream is the more
urgent failure — the reader stays on the last release it holds, so the data
goes stale rather than wrong.
