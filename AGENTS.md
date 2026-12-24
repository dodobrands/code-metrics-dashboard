# Analytics changes

- Keep a separate work-account Metrika counter for each project and platform in `apps.json`. Reuse the counter for the exact published app URL; never share its ID across pages.
- Keep event identifiers, parameters and firing rules in the shared `app.js`. Update the [analytics guide](docs/analytics.md) when they change.
- When adding an app, leave `metrika` out and ask Aleksey Berezka [for a counter](docs/analytics.md#get-a-counter).
- When creating a counter or changing analytics, [align the counters](docs/analytics.md#align-the-counters) and verify every counter through the Management API. `node scripts/layout.test.mjs` checks the local IDs, not remote goals or settings.
