# PR #6438 review follow-up

Tested head [14acf3e7b](https://github.com/voronond/sure/commit/14acf3e7b306b264aebf6a60c596001bcffd8b9c). All browser captures used repository fixtures in an isolated test environment.

The new classic regression failed on the reviewed head at 1024 px. The purchase category was 77.84 px left of its header. After the fix, the test checks ordinary and investment categories against the Category header at 1024 and 1500 px, and also checks Category on a merchant page.

- [Browser tests](logs/system.log.gz) passed all 62 cases with 667 assertions. They cover Transactions and Account Activity in classic and compact layouts, mobile, transfers, pending amounts, and filter state.
- [Controller and search tests](logs/focused.log.gz) passed all 129 cases with 699 assertions. They cover Transactions filters, merchant pages, and activity and transaction search.
- [Changed Ruby files](logs/lint-ruby.log.gz) and [changed ERB templates](logs/lint-erb.log.gz) passed lint. [Screenshot capture](logs/screenshots.log.gz) passed 38 fixture assertions.

| Surface | Classic desktop | Classic mobile | Compact desktop | Compact mobile |
| --- | --- | --- | --- | --- |
| Account Activity | [Image](classic-activity-desktop.png) | [Image](classic-activity-mobile.png) | [Image](compact-activity-desktop.png) | [Image](compact-activity-mobile.png) |
| Transactions | [Image](classic-transactions-desktop.png) | [Image](classic-transactions-mobile.png) | [Image](compact-transactions-desktop.png) | [Image](compact-transactions-mobile.png) |

Also see [classic Transactions at 1024 px](classic-transactions-1024.png), [classic merchant page](classic-merchant-desktop.png), and [classic Transactions without a visible investment account](classic-transactions-no-investment.png).

To reproduce the screenshots, copy [capture.rb](capture.rb) to `tmp/capture-6438-dec29.rb` in the checked-out application. Prepare an isolated fixture test database, build Tailwind, and run `RAILS_ENV=test DISABLE_PARALLELIZATION=true bundle exec ruby -Itest tmp/capture-6438-dec29.rb -n /capture/ -v`.
