# brand-kit

The single home of the ZarishHealth brand: the mark, the app icons, the social cards,
the badges, the design tokens and the guidelines. Every other repository takes the
brand files it needs from here; no second copy is edited by hand.

**Version 1.0.0** · 237 files · MIT for the artwork and the tokens, trademark reserved.

## What is here

| Path | Contents |
| --- | --- |
| `logo/` | Horizontal, stacked and wordmark lockups, plus background plates |
| `icon/` | The symbol alone, transparent and plated |
| `favicon/` | `.ico`, adaptive SVG, PNG 16→512, Safari pinned tab |
| `app-icon/` | iOS, iPadOS, Android (including maskable), PWA, macOS, Windows, watchOS, tvOS |
| `avatar/` | GitHub, social, Slack, Discord, npm, Docker, Gravatar |
| `social/` | Open Graph, X, GitHub, LinkedIn, WhatsApp cards |
| `banner/` | README, docs, social, email, slides, splash |
| `badge/` | README shields, SVG and PNG |
| `pattern/`, `reference/` | Backgrounds, print watermark, palette and clear-space sheets |
| `brand-tokens.json`, `brand.css` | Design tokens (DTCG format) and CSS custom properties |
| `head-snippet.html`, `site.webmanifest`, `browserconfig.xml` | Paste-ready web configuration |
| `BRANDING.md` | The guidelines — read this before using the mark |
| `ASSETS-INDEX.md` | Every file with its size |

## Consuming it

A consuming repository does not copy brand files by hand. It declares the parts it
mirrors in `brand.toml`, and the kit's script produces and verifies the mirror:

```sh
# in the consuming repository, with this repository checked out beside it
../brand-kit/scripts/brand-sync.sh --update   # copy and write brand.lock
../brand-kit/scripts/brand-sync.sh --check    # verify brand.lock
```

`scripts/check.sh` in the consuming repository runs `--check`, so a stale or edited
asset fails the local check. There is no submodule and no network fetch: the kit is a
sibling directory, and `brand.lock` records the SHA-256 of every mirrored file.

## Verify

```sh
scripts/check.sh              # json, tokens, index, naming, reuse, gitleaks
scripts/check.sh index        # only the named checks
```

No workflow is committed: every check runs on the machine that made the change. A
check whose tool is missing is reported as skipped — never as passing.

## Rules

- **File names are frozen.** Hot-links and published pages depend on
  `zarishhealth-<type>-<target>[-<variant>][-<WxH>].<ext>`. Renaming is a breaking
  change, not a tidy-up.
- `ASSETS-INDEX.md` and the counts in `BRANDING.md` are generated data. Regenerate
  them; do not adjust a number by hand.
- No font binaries. Every wordmark is an outlined vector, so nothing here needs a
  typeface installed.
- The trademark is not licensed. See `LICENSE`.

## Licence

MIT for the artwork, the tokens and this documentation — `LICENSE`, with the
canonical text in `LICENSES/MIT.txt`. The ZarishHealth name and mark are separate and
are not granted.
