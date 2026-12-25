# frozen_string_literal: true

require 'test_helper'

class FactListComponentTest < ViewComponent::TestCase
  test 'renders a label and value for each fact' do
    render_inline(FactListComponent.new) do |facts|
      facts.with_fact(label: 'Email', value: 'a@example.com', additional_classes: 'qa-email')
      facts.with_fact(label: 'Status', value: 'Joined')
    end

    assert_selector '.qa-fact', count: 2
    assert_selector '.qa-fact dt', text: 'Email'
    assert_selector '.qa-fact dd.qa-email', text: 'a@example.com'
  end
end
