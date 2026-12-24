# Moved to mobile-engineering.dodo-ai-platform.io

The engineering dashboards for Dodo's mobile apps now live at
**https://mobile-engineering.dodo-ai-platform.io/**. Their source moved to
`dodo-ai-platform/mobile-engineering`, which is private; the history up to the move stays here.

This repository only redirects the old address, `dodobrands.github.io/code-metrics-dashboard`.
Keep it, and keep its name: GitHub Pages
[does not redirect after a rename](https://docs.github.com/en/repositories/creating-and-managing-repositories/renaming-a-repository).

`build.sh` stamps `redirect.html` into every old address; `.github/workflows/deploy.yml` publishes
the result on every push to `main`.
