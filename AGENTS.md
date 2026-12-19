# totto2727/x

Focused MoonBit utility packages: `any_collection`, `copy`, `nonempty`, `path`, and `json`.

## Commands

Run from the repository root inside `nix develop`:

- `moon fmt --check` — Verify formatting (`moon fmt` to format).
- `moon check --deny-warn` — Type-check every package and reject warnings.
- `moon build` — Build every package.
- `moon test` — Run the full test suite and checked documentation examples.
- `moon check src/<pkg>/README.mbt.md` / `moon test src/<pkg>/README.mbt.md` — Check and test a package README.
- `moon package --list` — Inspect files included in the Mooncakes package.
- `nix flake check --all-systems --no-build` — Evaluate the Nix flake across all systems.

## Rules

- Preserve the `source = "./src"` layout and import packages by their published subpaths (`totto2727/x/<pkg>`).
- Keep `copy` independent of serialization and path packages.
- Expose typed `FlattenJsonError` failures for JSON path parsing and reconstruction; do not replace typed failures with unchecked aborts.
- Keep flattening limits, path formats, empty-container behavior, and conflict detection aligned across implementation, tests, and `///` doc comments.
- Keep root `README.mbt.md` as the physical module overview with relative symlink `README.md -> README.mbt.md`. Keep package details in `src/<pkg>/README.mbt.md` (no nested `README.md` symlinks).
- Keep committed documentation in English, and update `moon.mod` and lock files together when metadata or dependencies change.
