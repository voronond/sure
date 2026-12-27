# PR #6438 verification — December 27, 2026

Code: [`da89d9efe`](https://github.com/voronond/sure/commit/da89d9efeacc005afd8a153bb5e044aa86ce3bd0).

All checks used isolated Docker databases with repository fixtures. No deployed financial data was accessed. Runtime: Ruby 3.4.13, PostgreSQL 18, Chromium 156. Every tracked file in the validation snapshot matched the committed source checksums.

## Results

- [Browser regressions](logs/system.log.gz): 75 tests, 700 assertions, zero failures, errors or skips. Covers Activity and Transactions filtering, classic/compact desktop/mobile layouts, combined category filters, inline-edit URL state, mixed-account alignment, grouped/flat rows, pending amounts and sidebar containment.
- [Trade controller tests after correcting the subtitle expectation](logs/trades-controller.log.gz): 48 tests, 309 assertions, zero failures or errors. Checks the date/activity separator and clearing an activity label without leaving an orphan bullet.
- [Completed full Rails run](logs/rails-full.log.gz): 24,981 tests, 278,158 assertions, one failure, zero errors, 32 skips. The only failure was the previous assertion forbidding every bullet in trade subtitles. That assertion was corrected and the controller file passed as reported above. An already-running full rerun remained in progress at publication.
- [RuboCop](logs/rubocop.log.gz) passed; the [final changed test](logs/rubocop-test.log.gz) was also linted successfully.
- [ERB lint](logs/erb-lint.log.gz) passed for all 925 templates; the [last three template adjustments](logs/erb-final.log.gz) were rechecked successfully.
- [Biome](logs/biome.log.gz): 166 files checked successfully.
- [Brakeman](logs/brakeman.log.gz): zero errors and zero security warnings.
- [Screenshot capture](logs/screenshots.log.gz): one case, 28 assertions, zero failures or errors. All eight images below were visually checked. The application and browser-test files are unchanged by the final controller-test expectation correction.

The source snapshots omit Git metadata, so the version helper prints Git warnings in the raw test logs. These are separate from the Minitest results above. Logs are gzip-compressed without filtering.

## Screenshots

| Surface | Classic desktop | Classic mobile | Compact desktop | Compact mobile |
| --- | --- | --- | --- | --- |
| Account Activity | [Image](classic-activity-desktop.png) | [Image](classic-activity-mobile.png) | [Image](compact-activity-desktop.png) | [Image](compact-activity-mobile.png) |
| Transactions | [Image](classic-transactions-desktop.png) | [Image](classic-transactions-mobile.png) | [Image](compact-transactions-desktop.png) | [Image](compact-transactions-mobile.png) |

Desktop shows separate Activity Type and Category columns. Narrow compact rows show date, activity type and category. Trade rows have no category.

To reproduce the fixture screenshots, copy [capture.rb](capture.rb) into `tmp/capture-6438-dec27.rb` in the checked-out application, prepare an isolated test database and real Tailwind build, then run:

```sh
RAILS_ENV=test DISABLE_PARALLELIZATION=true bundle exec ruby -Itest tmp/capture-6438-dec27.rb -n /capture/ -v
```

## Upstream CI

The new head's [Pull Request](https://github.com/we-promise/sure/actions/runs/52089733249), [AI live](https://github.com/we-promise/sure/actions/runs/52089733383), and [Pipelock](https://github.com/we-promise/sure/actions/runs/52089733258) workflows require maintainer approval. The contributor cannot approve them; GitHub returned HTTP 403. Local results do not replace green upstream checks.
