require_relative "../test/system/investment_activity_test"

class CurrentActivityEvidence < InvestmentActivityTest
  test "capture classic and compact on desktop and mobile" do
    output = Rails.root.join("tmp/validation-6438-dec27/screenshots")
    FileUtils.mkdir_p(output)
    user = users(:family_admin)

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

        visit transactions_url(q: { activity_types: [ "Sell" ] })
        assert_selector "##{dom_id(@sale)}"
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
  end
end
