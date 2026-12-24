# Add an app

1. Make sure the app's repository already writes to `code-metrics` under its `owner/name` — the
   dashboard reads with one shared token and needs no new secret.
2. Add an entry to `apps.json`: `dir`, `repo`, `brand`, `platform`, `title`,
   `description`, `ogTitle`, `ogDescription`, `lede`, `roadmap`, and `metrika` (a separate counter for this app and platform; leave it out until the counter exists, and the page goes live without analytics).
   `brand` and `platform` make the page heading and place the link in the app switcher.
   After a new entry, check at 1024px that the pinned switcher does not cover the header.
   Match the goals and settings on the other counters before publishing; see [Align the counters](analytics.md#align-the-counters).
3. Create `<dir>/charts.json`. Keep the chart rules the existing specs follow: one unit per
   chart, series within an order of magnitude of each other, one "good" direction per chart,
   `share` only for a true partition. For a `bar` chart with `toggle` groups, add a `shorten`
   rule if the series keys are module paths (see [Data pipeline](build-and-deploy.md#data-pipeline)).
4. Optionally add `page.json`, `sections.html`, `roadmap/`, `mascot.html` (+ `phrases.json`).
5. Add the app's card to `og.json`.
6. Run the [local checks](../CONTRIBUTING.md#checks). The deploy loop and app switcher pick up the new entry in
   `apps.json`. Apps that use existing chart types share the same renderer.

The first deploy may find no data yet — a repository's backfill takes a few nightly runs.
The build then writes empty chart files and the page stands with its header, roadmap and
sections; charts appear as the series arrive.

## Files in the app directory

| File | Required | What it is |
|---|---|---|
| `charts.json` | yes | the chart spec: id, group, title, note, kind, series — by **store names**, the metric names as the app's repository writes them. Shared by the page and the build. |
| `page.json` | no | `labels` (store name → legend label), `groupNotes` (a paragraph under a chart group's heading), `hero` (the headline as shares of one chart's last values: `{ chart, noun, parts: [{ series, text, class? }] }`). `sharedRange` puts charts with `selfBounds` on the dates picked in the range selector, instead of each on its own first and last point; All time still shows them on their own dates. Without a page config: built-in labels, no notes, the Swift 6 headline when the data has one. |
| `sections.html` | no | product sections that belong to this app only, inserted under the charts. Its link text is the one place a non-Latin proper noun is allowed (a channel's own title) — see `scripts/latin-only.mjs`. |
| `mascot.html` | no | the footer easter egg's button — the app's own creature, carrying `id="mascot"`. Without it: the dodo. |
| `phrases.json` | no | the lines that creature says, replacing the shared `phrases.json` wholesale — an app whose mascot is not the dodo needs its own, because much of the shared list speaks as the bird. A non-empty array of non-empty strings, or the build fails. Without it: the shared list. |
| `roadmap/` | if `roadmap: true` | either `kaiten.json`, and the roadmap comes from Kaiten only — see [Roadmap from Kaiten](roadmap.md) — or hand-written cards: `index.json` (columns and their card ids) and one `<id>.json` per card: `title`, `description` (HTML), optional `progress` (0…1) — shown as a percentage on In Progress cards only. |
| `data/` | generated | `meta.json` and `charts/<id>.json`, written at build time from the service; gitignored. |
