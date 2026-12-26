# frozen_string_literal: true

require 'test_helper'

class FieldHelpComponentTest < ViewComponent::TestCase
  test 'renders a help button that points to the help template' do
    render_inline(FieldHelpComponent.new(template_id: 'tolerance_help'))

    assert_selector 'button.qa-field-help[data-controller="help-tooltip"]'
    assert_selector 'button.qa-field-help[data-help-tooltip-template-id-value="tolerance_help"]'
  end
end
