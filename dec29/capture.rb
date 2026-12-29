require_relative "../test/system/investment_activity_test"

class CurrentActivityEvidence < InvestmentActivityTest
  test "capture classic and compact on desktop and mobile" do
    output = Rails.root.join("tmp/validation-6438-dec29/screenshots")
    FileUtils.mkdir_p(output)
    user = users(:family_admin)
    user.update!(show_ai_sidebar: false)
    @sale.update!(name: "Example stock plan sale")
    grocery = create_transaction(account: accounts(:depository), name: "Example grocery purchase", amount: 25, category: categories(:food_and_drink))
    grocery.transaction.update!(merchant: merchants(:amazon))

    [ false, true ].each do |compact|
      layout = compact ? "compact" : "classic"
      user.update!(preferences: user.preferences.merge("preview_features_enabled" => true, "transactions_compact" => compact))

      [ 2400, 390 ].each do |width|
        device = width == 390 ? "mobile" : "desktop"
        page.current_window.resize_to(width, 1000)
        visit account_url(@account, tab: "activity", q: { activity_types: [ "Sell" ] })
        assert_selector "##{dom_id(@sale)}", text: @category.name
        assert_selector "##{dom_id(@trade)}"
        assert_no_selector "##{dom_id(@dividend)}"
        feed = find("##{dom_id(@account, 'entries')} > div", match: :first)
        page.execute_script(<<~JS, feed)
          const element = arguments[0];
          const main = element.closest("main");
          main.scrollTop += element.getBoundingClientRect().top - main.getBoundingClientRect().top - 12;
        JS
        if width == 390
          page.save_screenshot(output.join("#{layout}-activity-#{device}.png"))
        else
          feed.native.save_screenshot(output.join("#{layout}-activity-#{device}.png"))
        end

        visit transactions_url(q: { search: "Example" })
        assert_selector "##{dom_id(@sale)}"
        assert_selector "##{dom_id(grocery)}", text: grocery.transaction.category.name
        assert_no_selector "##{dom_id(@dividend)}"
        within "##{dom_id(@sale)}" do
          assert_text @category.name
          assert_text "Sell" if compact
          if width == 2400
            assert_selector "##{dom_id(@sale.transaction, 'category_menu_desktop')}", text: @category.name
          end
        end
        page.save_screenshot(output.join("#{layout}-transactions-#{device}.png"))
      end
    end

    user.update!(preferences: user.preferences.merge("transactions_compact" => false))
    page.current_window.resize_to(1024, 1000)
    visit transactions_url(q: { search: "Example" })
    header = find("#transactions p", exact_text: "CATEGORY")
    [ @sale, grocery ].each do |entry|
      category = find("##{dom_id(entry.transaction, 'category_menu_desktop')}", text: entry.transaction.category.name)
      assert_in_delta column_left(header), column_left(category), 1
    end
    page.save_screenshot(output.join("classic-transactions-1024.png"))

    page.current_window.resize_to(1440, 1000)
    visit merchant_url(merchants(:amazon))
    assert_no_selector "#transactions p", exact_text: "ACTIVITY TYPE"
    header = find("#transactions p", exact_text: "CATEGORY")
    category = find("##{dom_id(grocery.transaction, 'category_menu_desktop')}")
    assert_in_delta column_left(header), column_left(category), 1
    page.save_screenshot(output.join("classic-merchant-desktop.png"))

    @account.update!(owner: users(:family_member))
    visit transactions_url(q: { search: "Example" })
    assert_no_selector "#transactions p", exact_text: "ACTIVITY TYPE"
    assert_selector "##{dom_id(grocery.transaction, 'category_menu_desktop')}", text: grocery.transaction.category.name
    page.save_screenshot(output.join("classic-transactions-no-investment.png"))
  end
end
