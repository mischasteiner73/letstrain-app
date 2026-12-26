# frozen_string_literal: true

require 'test_helper'

class FormGroupWrapperComponentTest < ViewComponent::TestCase
  test 'renders a help button that points to the help template' do
    render_inline(FormGroupWrapperComponent.new(title: 'Tolerance', help_template_id: 'tolerance_help')) { 'Fields' }

    assert_selector 'h2', text: 'Tolerance'
    assert_selector '.qa-field-help[data-controller="help-tooltip"]'
    assert_selector '.qa-field-help[data-help-tooltip-template-id-value="tolerance_help"]'
  end

  test 'renders no help button without a help template' do
    render_inline(FormGroupWrapperComponent.new(title: 'Tolerance')) { 'Fields' }

    assert_no_selector '.qa-field-help'
  end

  test 'a help template needs a title' do
    error = assert_raises(ArgumentError) { FormGroupWrapperComponent.new(help_template_id: 'tolerance_help') }

    assert_match(/Title must be given/, error.message)
  end
end
