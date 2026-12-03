# Contributing

## Set up the tools

- Install everything with `mise install`, and the libraries with `npm ci`. Once mise is
  installed, call any tool directly — `biome`, `esbuild`, `swift`, `codemetrics` — with no
  `mise exec` prefix; mise puts them on `PATH`. Build the bundle: `bash scripts/build.sh`.
- Install the git hooks once: `./scripts/hooks/install.sh` — pre-commit auto-typographs
  authored text and runs the [checks below](#checks).
- `main` is protected: changes land via PR with a green `lint` check.

## Local development

Validate the whole site against **real metrics** with one command — it fetches every app from
the service, builds the data + bundle, and serves the site:

```
bash scripts/preview.sh          # → http://localhost:8000/<dir>/  (PORT overrides)
```

Credentials come from the environment, or 1Password (vault Mobile) as a fallback:
`CODEMETRICS_URL` and `CODEMETRICS_TOKEN` (a read token; read from `op` if unset). Everything
the build writes is gitignored, so a local build never leaves the checkout dirty.

To build one app from a saved snapshot instead of the live service:

```
node scripts/render-pages.mjs                                                 # stamp the pages
(cd <dir> && swift run --package-path ../Tools/DashboardBuild build path/to/raw.json)
(cd <dir> && swift run --package-path ../Tools/DashboardBuild build-roadmap)  # if it has one
python3 -m http.server 8099  # then visit http://localhost:8099/<dir>/
```

## Checks

CI (`.github/workflows/lint.yml`) runs, and so does the pre-commit hook:

| Check | What it guards |
|---|---|
| `biome check .` | JS/JSON/CSS lint |
| `node scripts/render-pages.mjs && html-validate index.html ./*/index.html` | every stamped page is valid HTML |
| `actionlint` | the workflows |
| `node scripts/typography.mjs` | authored text is typographed — templates, `apps.json`, `phrases.json`, and per app `charts.json`, `page.json`, `sections.html`, `mascot.html`, `phrases.json`, roadmap cards |
| `node scripts/latin-only.mjs` | every letter in the sources is Latin — this is a public English site. One exemption: the link text of an app's `sections.html`, where a channel's own title is a proper noun |
| `node scripts/latin-only.test.mjs` | the guard's one exemption: link text in an app's `sections.html`, and nothing else |
| `node scripts/typo.test.mjs` | the client-side typography |
| `node scripts/layout.test.mjs` | the layout on a two-app fixture and on the real `apps.json`: root redirect, switcher, relative links, og cards, per-app pages and unique Metrika counter IDs |
| `node scripts/page.test.mjs` | `page.json` and `phrases.json` handling: labels, notes, the hero, the mascot's lines, and nothing fetched without the file |
| `bash scripts/layout-dry-run.sh` | the whole per-app pipeline on the fixture with a stubbed fetch, in a scratch copy |
| `bash scripts/build-fixture-test.sh` | the data build on fixtures: live-series filter, `shorten`, roadmap progress, an app with no data yet, typography of `page.json` |

## Dependencies

Nothing is vendored. Every dependency comes from one of three places:

- **mise** (`mise.toml`, pinned by `mise.lock`) — every CLI tool: Node, Swift, esbuild, Biome,
  html-validate, actionlint, Python, and `codemetrics` (the metrics fetcher). The full set
  installs in every environment — local, lint CI, deploy — with no per-environment scoping,
  because mise caches installs so reinstalling everything is cheap. Tools are always `latest`
  in `mise.toml`; `mise.lock` pins the exact versions. Bump with `mise up`.
- **npm** (`package.json`) — browser libraries (Chart.js + zoom plugin) and the typography
  tool (typopo). esbuild bundles them into `bundle.js`; `node_modules` is never shipped.
  Bump with `npm update`.
- **Google Fonts** — the Martian Mono webfont, via a `<link>` in `templates/app.html`.

`codemetrics` is a private cross-org release, so mise needs a GitHub token that can read it (CI
mints one from the `dodo-ai-code-metrics-reader` app, see [Deploy](docs/build-and-deploy.md#deploy)). Without the token mise errors
on that one tool and installs the rest — fine for any local work that doesn't fetch metrics.
