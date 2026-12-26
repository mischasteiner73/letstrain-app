# frozen_string_literal: true

require 'test_helper'

class ContentComponentTest < ViewComponent::TestCase
  test 'shows the page help opener only with a help text' do
    render_inline(ContentComponent.new(title: 'Page', has_help_text: true)) { 'Body' }

    assert_selector '.page-help-opener'

    render_inline(ContentComponent.new(title: 'Page')) { 'Body' }

    assert_no_selector '.page-help-opener'
  end
end
