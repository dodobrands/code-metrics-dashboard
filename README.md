# Dodo — Engineering dashboards

Public engineering pages for Dodo's mobile apps, one per app: a roadmap, product links, and a
live view of the codebase's modernization metrics from the `code-metrics` service.

**Live: https://dodobrands.github.io/code-metrics-dashboard/** — the root redirects to the first
app; every app lives at `…/<dir>/`, and that is the link to share.

| App | Repository | Page |
|---|---|---|
| Dodo Pizza iOS | `dodobrands/dodo-mobile-ios` | [`dodo-ios/`](https://dodobrands.github.io/code-metrics-dashboard/dodo-ios/) |
| Drinkit Android | `dodobrands/drinkit-mobile-android` | [`drinkit-android/`](https://dodobrands.github.io/code-metrics-dashboard/drinkit-android/) |
| Drinkit iOS | `dodobrands/drinkit-mobile-ios` | [`drinkit-ios/`](https://dodobrands.github.io/code-metrics-dashboard/drinkit-ios/) |
| Dodo Pizza Android | `dodobrands/dodo-mobile-android` | [`dodo-android/`](https://dodobrands.github.io/code-metrics-dashboard/dodo-android/) |
| MyDodo Flutter | `dodopizza/flutter_drive` | [`mydodo/`](https://dodobrands.github.io/code-metrics-dashboard/mydodo/) |

## Preview locally

With the [tools and read credentials](CONTRIBUTING.md#local-development) in place, run `bash scripts/preview.sh` and open `http://localhost:8000/dodo-ios/`.

## Guides

- [Add an app](docs/adding-an-app.md) — connect a project and platform, configure its charts and publish the page.
- [Publish a roadmap card](docs/roadmap.md) — edit a card in Kaiten or connect a new board.
- [Measure site usage](docs/analytics.md) — compare visitors and interactions, and keep the app counters aligned.
- [Build and deploy](docs/build-and-deploy.md) — trace chart data from its source to GitHub Pages.
- [Contribute](CONTRIBUTING.md) — set up the tools, preview changes and run the checks.
