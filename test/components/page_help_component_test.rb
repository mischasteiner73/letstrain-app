# frozen_string_literal: true

require 'test_helper'

class PageHelpComponentTest < ViewComponent::TestCase
  test 'renders the help dialog with title and content' do
    render_inline(PageHelpComponent.new(title: 'Help')) { 'Explanation' }

    assert_selector 'dialog#page-help-modal', text: 'Help', visible: :all
    assert_selector 'dialog#page-help-modal .page-help.content', text: 'Explanation', visible: :all
  end
end
