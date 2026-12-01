# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## What this repo is

The reference implementation of **LOCMAF** (Low Overhead CMAF for MOQ), a compact CMAF packaging for MoQ Transport:

- **Go module** `github.com/Eyevinn/locmaf` at the repo root — the codec (`package locmaf`), the `vi64/` varint subpackage (stdlib-only), and `conform/`, the shared conformance core. `conform` operates purely on byte slices and parsed mp4 boxes (no file/network I/O): `Verify`, `Dump`, `Align`, `LoadCMAF`, the report types, and the field-level normalization explainer. The `cmd/locmaf` CLI (`align`, `pack`, `dump`, `verify`, plus `vectors gen`/`vectors check`) and the browser build `cmd/locmaf-wasm` are both thin layers over `conform` — so the command line and the client-side checker at locmaf.dev/tools/ share one code path and give identical verdicts. Keep them thin: conformance logic belongs in `conform`, not in either front-end. The `testdata/vectors` golden corpus is derived from the codec by `internal/vectorgen` and pinned by CI — regenerate with `vectors gen` after any wire or canonical change.
- **`web/`** — the locmaf.dev explainer site, MARP slide deck, and the `/tools/` in-browser conformance checker (the `cmd/locmaf-wasm` build). It is a separate stub Go module (`web/go.mod`) so Go tooling and the module zip ignore it. See `web/CLAUDE.md` for site guidance (build, wasm step, theme, diagram color conventions).

## Spec source of truth

The Internet-Draft `draft-einarsson-moq-locmaf` — source in `Eyevinn/locmaf-id`, published via the datatracker. **One packaging version at a time**: this module implements exactly one LOCMAF packaging version (currently `"0.4"`, defined by `draft-einarsson-moq-locmaf-02` and signaled in the catalog as `"packagingMetadata": "version=0.4"`, which replaced the `locmafVersion` track field); older packaging versions are reachable via old module tags, not runtime switches. Cite the version-independent draft URL, never a pinned revision.

## Commands

```sh
go build ./...        # from the repo root (or the moq-workspace root via go.work)
go test ./...
make lint             # golangci-lint run
cd web && npm run build   # build the site; deploy with ./update_site.sh from the root
```

This repo is normally checked out inside the moq-workspace Go workspace (`../go.work` has `use ./locmaf`), so moqlivemock picks up local changes instantly. Releases are plain semver tags `vX.Y.Z` at the root, reserved for the Go module; `CHANGELOG.md` records which packaging version each release implements.

## On a packaging-version bump

Three places move together: the `locmaf.Version` constant, the moqlivemock catalog gate, and the locmaf.dev version strings (see `web/`). The msf-catalog-validator checks only the form of the version (`x.y`), so it moves only when the signaling changes, as it did when 0.4 moved the version into `packagingMetadata`.
