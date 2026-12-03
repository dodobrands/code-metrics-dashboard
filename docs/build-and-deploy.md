# Build and deploy

One static site, one shared bundle, a directory per app. Everything shared lives at the root,
everything an app owns lives in its directory, and every link between them is relative: this is
a project-path Pages site (`github.io/<repo>/`), so a root-absolute `href="/…"` would resolve
to `dodobrands.github.io/…` and 404.

**Shared**

- `apps.json` — the list of apps: directory, repository, names and blurbs, whether it has a
  roadmap. The switcher in the controls bar is built from it.
- `templates/app.html`, `templates/root.html` — the page template and the root redirect.
  `scripts/render-pages.mjs` stamps them into `<dir>/index.html` and `index.html` at build
  time; generated pages are gitignored and never committed. It links `style.css` and
  `bundle.js` as `?v=<hash of the file>`: GitHub Pages lets browsers cache everything for 10
  minutes, and a fresh page with a stale stylesheet renders broken. So `bundle.js` must be
  built before the pages are stamped, as `deploy.yml` and `scripts/preview.sh` do.
- `app.js` (+ `lib/page.js`) — renders the charts with **Chart.js** (+ zoom plugin), bundled
  by esbuild into `bundle.js` (gitignored). It fetches `charts.json`, `page.json` and `data/`
  relative to the page, so it knows nothing about which app it is drawing.
- `style.css` — the shared look: Martian Mono display type (Google Fonts), Swift-orange
  accent, auto light/dark, one spacing scale (`--sp-*`).
- `og.json` — one share card per app (`output: "<dir>/og.png"`, `eyebrow` for the small line
  above the title) plus the root card, rendered by `scripts/og-image.sh` at deploy.
- `Tools/DashboardBuild` — the Swift build tools, `build` and `build-roadmap`. They resolve
  `charts.json`, `data/`, `roadmap/` and `index.html` against the working directory, which is
  why an app is a directory.

## Data pipeline

Metrics come from the `code-metrics` service. Data is **never committed** — it is generated at
publish time and injected into the Pages artifact only.

> **Only two sources.** A page reads metric values only from `code-metrics`; the only other
> allowed source is Kaiten, for the roadmap. Nothing is read from an app's repository or anywhere
> else. A metric that is missing goes into `code-metrics` first, from the producer repo's CI.

```
bash scripts/build-apps.sh   # stamp pages, then per app: fetch → build → roadmap, inside <dir>/
```

Per app: `codemetrics get --compact --repo <repo>` (or the HTTP API with `CODEMETRICS_URL` +
`CODEMETRICS_TOKEN` when the CLI isn't installed) into `<dir>/data/raw.json`, then
`swift run --package-path Tools/DashboardBuild build data/raw.json` with `<dir>` as the working
directory, and `build-roadmap` where `apps.json` says so.

- `<dir>/data/meta.json` — shared x-axis bounds, repo, updated date, year span, and the
  headline stats the build derives (the Swift 6 share, when `SWIFT_VERSION` is in the data).
- `<dir>/data/charts/<id>.json` — one file per chart, holding **only** that chart's series,
  under the store names; labels are the page's job.
- `bar` charts with `toggle` groups get two more rules at build time: only series alive at the
  group's newest commit are kept (a module renamed away would otherwise keep its bar forever),
  and a group's `shorten` rule — `{ dropSegments, dropSuffixes, collapseRepeats }` — turns a
  module path into the bar label (`contexts/common/payment/payment-impl` → `common/payment`),
  prefix kept; keys that shorten alike keep their full names.

> **Deploy only what's drawn.** Every deployed chart file carries exactly the points a chart
> plots — metric, date, value — and nothing else. Reduce the service's richer shapes to the
> drawn value at build time: a `SWIFT_VERSION` per-target map → a version histogram; a
> `SwiftUI`/`UIKit` count → derived from the type counts; a deprecation message → its symbol.
> Never ship raw data a chart doesn't render.

## Deploy

`.github/workflows/deploy.yml` runs on every push to `main`, daily, and on demand. It installs
tools via **mise**, builds `bundle.js` (`npm ci` + esbuild), runs `scripts/build-apps.sh` for
every app in `apps.json`, renders the share cards, and deploys the whole tree to GitHub Pages.

It fetches metrics with the org variable `CODEMETRICS_URL` (the service base URL,
`https://code-metrics.dodo-ai-platform.io`) and the secret `CODEMETRICS_READ_TOKEN` (one read
token covers every repository). mise installs `codemetrics` from the private
`dodo-ai-platform/code-metrics` release with a token of the `dodo-ai-code-metrics-reader` GitHub
App, minted in the job from the org variable `CODEMETRICS_READER_APP_CLIENT_ID` and the org
secret `CODEMETRICS_READER_APP_PRIVATE_KEY`.
