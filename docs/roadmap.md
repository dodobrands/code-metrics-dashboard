# Roadmap from Kaiten

An app's roadmap comes either from Kaiten or from hand-written JSON in `roadmap/`, never both:
an app with `roadmap/kaiten.json` takes Kaiten's cards only, pulled at every deploy. Drinkit
Android uses hand-written cards. Dodo iOS and Dodo Android use Kaiten.

## Put a card on the page

Open the epic or project in Kaiten and fill three fields (on the Dodo.Epic and Dodo.Project
card types):

| Field | What to put |
|---|---|
| **Roadmap: publish** | tick it |
| **Roadmap: title (EN)** | the card's title on the page, in English. A ticked card without it is skipped, with a warning in the deploy log. |
| **Roadmap: description (EN)** | the dialog text, in English Markdown: paragraphs, `- ` and `1. ` lists, `**bold**`, `*italic*`, `` `code` ``, `[links](https://…)` |

The card must also match the app's filters (below). It appears on the next deploy, which runs
nightly or on a push to `main`, or start one by hand from the Deploy workflow.

What the page shows is worked out from Kaiten, never typed in:

- **Column** — from the type of the Kaiten column: a queue column (Backlog) → Backlog, a done
  column → Done, anything in between (Discovery, Delivery, Rollout, Post Analysis, In Progress)
  → In Progress. Cards in a column named Cancelled are left out.
- **Progress**, on In Progress cards: the share of the card's child cards that are done. A child
  with children of its own counts as those children, so a project's progress is the tasks of
  its epics. A card listed under `progressSource` (below) takes its progress from the
  dashboard's chart data instead.
- **Order** — Done newest first; the other columns in the order the cards were created.

Untick **Roadmap: publish** to take a card off the page; to fix its text, edit the two English
fields.

## Connect an app

Add `<dir>/roadmap/kaiten.json` with the Kaiten filters for that app. Each filter is a set of
`GET /cards` query parameters, optionally with a `platformId` to match in the card’s Platforms field.
The remaining parameters go to Kaiten unchanged
(`board_id`, `lane_id`, `type_id`, `tag_ids`, …). Of the cards the filters return, only ticked
ones are published. Dodo iOS reads the iOS-guild lane, the Technical lane of Projects, and
the QA-guild lane for cards whose Platforms include iOS:

```json
{
  "filters": [
    { "board_id": 1072766, "lane_id": 1374853 },
    { "board_id": 1004113, "lane_id": 1967603 },
    { "board_id": 1072766, "lane_id": 1378002, "platformId": 106914 }
  ],
  "progressSource": {
    "58347915": { "chart": "tests-imports", "done": ["import Testing"], "left": ["import XCTest"] },
    "61588556": { "chart": "ui-interface-builder", "burndown": ["storyboard", "xib"] }
  }
}
```

Keep a filter as narrow as the app: a ticked card from another team's lane matching the filter
shows up on this page.

`progressSource` is for cards whose work a dashboard metric measures better than Kaiten's task
split — a migration is often three quarters done in code while its two big tasks are still
open. Key a card by its Kaiten id, name a chart id from `charts.json` and its series:

- `done` + `left` — progress is done ÷ (done + left) at the latest point: Swift Testing imports
  against XCTest ones.
- `burndown` — progress is 1 − the latest sum ÷ its peak: storyboards and xibs left, against the
  most there ever were.

A card not listed, or whose chart lacks data for any of the named series, falls back to its
Kaiten children, with a warning in the deploy log. `scripts/kaiten-roadmap.test.mjs` checks
every rule against the app's `charts.json` — a wrong chart id or series name fails lint.

## How it runs

`scripts/build-apps.sh` runs `scripts/kaiten-roadmap.mjs <dir>` for every app with a
`kaiten.json`, after the app's chart data is built, so `progressSource` can read it. The
script writes the cards into `<dir>/roadmap/kaiten/` (gitignored), and `build-roadmap` renders
them. It needs `KAITEN_URL` (repository variable) and `KAITEN_TOKEN` (repository secret; the
same token is in 1Password, vault **Mobile**, item **KAITEN_TOKEN**). `scripts/preview.sh`
fetches both by itself.

When the pull fails for any reason — no token, Kaiten down, no ticked cards — the page goes out
**without a roadmap**: the whole section is hidden, rather than shown empty or half-filled. The
deploy itself does not fail; the reason is a warning in its log.

The three field ids are in `scripts/kaiten-roadmap.mjs` (`PROP`).
