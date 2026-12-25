# frozen_string_literal: true

require 'application_system_test_case'

class TeamOptimizationRulesTest < ApplicationSystemTestCase
  test 'the admin changes the tolerance and switches a rule off and on' do
    sign_in_as :anna
    visit team_path(teams(:tennis_club))
    find('.qa-nav-item a', text: 'Planung').click
    find('.qa-second-level-navigation a', text: 'Optimierung').click

    assert_selector '.qa-rule-row', count: 4
    within('.qa-rule-row', text: 'Mit allen spielen') do
      find('.qa-edit-rule', match: :first, visible: :all).click
    end
    fill_in 'Toleranz', with: '0'
    click_button 'Speichern'

    assert_selector '.qa-rule-tolerance', text: '0'

    visit team_team_optimization_rules_path(teams(:tennis_club))
    within('.qa-rule-row', text: 'Anzahl Trainings') do
      find('.qa-deselect-rule', match: :first, visible: :all).click
    end

    assert_selector '.qa-select-rule', visible: :all, minimum: 1
  end
end
