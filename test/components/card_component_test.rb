# frozen_string_literal: true

require 'test_helper'

class CardComponentTest < ViewComponent::TestCase
  test 'renders the title and the content' do
    render_inline(CardComponent.new(title: 'Overview')) { 'Body text' }

    assert_selector '.qa-card-title', text: 'Overview'
    assert_selector '.qa-card', text: 'Body text'
  end

  test 'renders no title bar without a title' do
    render_inline(CardComponent.new) { 'Body text' }

    assert_no_selector '.qa-card-title'
  end
end
