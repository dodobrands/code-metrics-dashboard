# Site analytics

Each app has its own Yandex Metrika counter, its id in `apps.json` as `metrika`. The snippet in
`templates/app.html` starts only on `dodobrands.github.io`, so local previews stay out of the
stats. It records visits, the click and scroll maps, and sessions (Webvisor). `app.js` also
sends these JavaScript goals:

| Goal | When | Params |
|---|---|---|
| `range` | the charts switch to a picked range; a pick made while they load is sent once they appear, and not at all if loading fails | `range` — the chosen label |
| `zoom` | a chart is zoomed, once per chart per page load | `chart` — its title |
| `outbound` | any link off the site is clicked | `url` |
| `mascot_click` | each click on the footer mascot, including repeat clicks | — |

All counters also measure form submissions and messenger opens through Metrika’s built-in
goal types; `app.js` does not send extra events for them.

To measure mascot use, select the app’s counter and the `mascot_click` goal. Compare goal
completions (clicks) with visitors who reached the goal (distinct visitors) over the same period.

## Get a counter

Every app on the dashboard must have a counter. Aleksey Berezka ([@AllDmeat](https://github.com/AllDmeat))
creates it, aligns it with the others and adds its ID to `apps.json`. All counters live on the work
Yandex account, never on a personal one.

## Align the counters

For every `metrika` ID in `apps.json`, compare active goals by name, type and conditions, not by numeric ID. Add missing equivalents without deleting goals that hold history. Check automatic goals as well as the JavaScript goals above. Match Webvisor, click and link tracking, bounce tracking, automatic goals, time zone, robot filtering and the active “exclude my visits” filter. Read the goals and settings back from every counter after making changes.

The OAuth token of the work Yandex account (`metrika:read` +
`metrika:write`) is in 1Password, vault **Mobile Leads**, item **Yandex Metrika
code-metrics-dashboard**. Counters, goals and filters are managed through the
[Management API](https://yandex.ru/dev/metrika/en/management/), which has no official CLI:

```bash
T=$(op read "op://Mobile Leads/Yandex Metrika code-metrics-dashboard/credential")
curl -s "https://api-metrika.yandex.net/management/v1/counter/<id>/goals" -H "Authorization: OAuth $T"
```

A new JS goal is `POST …/counter/<id>/goals` with `Content-Type: application/x-yametrika+json`
and `{"goal":{"name":"…","type":"action","conditions":[{"type":"exact","url":"<goal>"}]}}`; the
goal name sits in `url`, not `value`. Each counter also has an "exclude my visits" filter, so
check goals from a private window.
