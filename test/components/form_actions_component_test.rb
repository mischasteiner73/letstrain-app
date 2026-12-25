# frozen_string_literal: true

require 'test_helper'

class FormActionsComponentTest < ViewComponent::TestCase
  test 'renders a save button and a cancel link when a back path is given' do
    render_inline FormActionsComponent.new(back_path: '/back')

    assert_selector '.qa-save', text: 'Speichern'
    assert_selector 'a.qa-cancel[href="/back"]', text: 'Abbrechen'
  end

  test 'renders only the save button without a back path and takes a custom title' do
    render_inline FormActionsComponent.new(save_title: 'Änderungen speichern')

    assert_selector '.qa-save', text: 'Änderungen speichern'
    assert_no_selector '.qa-cancel'
  end
end
