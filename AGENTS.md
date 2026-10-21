# AGENTS.md — brand-kit

**Scope:** this repository. The workspace rules are in
`/home/healthbgd/zarishhealth/GOVERNANCE.md`; where the two disagree, the stricter
rule wins. `CATALOGUE.md` §3 has the repository map, `BLUEPRINT.md` §17 the brand
publication rules.

## Verify

```sh
scripts/check.sh          # json, tokens, index, naming, reuse, gitleaks
scripts/check.sh index    # one or more named checks
```

No workflow is committed. A check whose tool is missing is reported as skipped —
never as passing.

## Cautions

- **File names are frozen.** `zarishhealth-<type>-<target>[-<variant>][-<WxH>].<ext>`
  is hot-linked from the org profile, the website and third-party sites. Renaming or
  moving an asset is a breaking change and needs a migration note in `CHANGELOG.md`.
- `ASSETS-INDEX.md` and the directory counts in `BRANDING.md` are **generated**. Fix
  the generator output, never a single number: the count check compares them with the
  files on disk and fails on a mismatch.
- **No font binaries.** Every wordmark is an outlined vector. Do not add a `.ttf`,
  `.otf` or `.woff2` — the typefaces named in `LICENSE` are third-party OFL works.
- **No third-party artwork** without a recorded licence and source. This repository
  is MIT plus a reserved trademark; adding someone else's mark changes that.
- The trademark grant is deliberately narrow. Do not widen the wording in `LICENSE`.
- A consuming repository mirrors a subset through `brand.toml` and `brand.lock`.
  Never copy assets into another repository by hand.
