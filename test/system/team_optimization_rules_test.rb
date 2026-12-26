# frozen_string_literal: true

require 'application_system_test_case'

class TeamOptimizationRulesTest < ApplicationSystemTestCase
  test 'the admin changes the tolerance' do
    sign_in_as :anna
    visit team_path(teams(:tennis_club))
    find('.qa-nav-item a', text: 'Planung').click
    find('.qa-second-level-navigation a', text: 'Optimierung').click

    assert_selector '.qa-rule-row', count: 5
    within('.qa-rule-row', text: 'Mit allen spielen') do
      find('.qa-edit-rule', match: :first, visible: :all).click
    end
    select '0', from: 'Toleranz'
    click_button 'Speichern'

    assert_selector '.qa-rule-tolerance', text: '0'
  end

  test 'the tolerance help opens as a tooltip' do
    use_javascript_driver
    sign_in_as :anna
    team = teams(:tennis_club)
    rule = team.team_optimization_rules.joins(:optimization_rule)
               .find_by!(optimization_rules: { name_id: 'playWithEverybody' })
    visit edit_team_team_optimization_rule_path(team, rule)

    assert_no_selector 'label .qa-field-help'
    assert_selector 'select#team_optimization_rule_tolerance + .qa-field-help'
    find('.qa-field-help').click

    assert_selector '.tippy-content .help-tooltip-content', text: 'Die Toleranz sagt, wie viele Begegnungen'
  end

  test 'the admin switches a rule off and on' do
    sign_in_as :anna
    visit team_team_optimization_rules_path(teams(:tennis_club))
    within('.qa-rule-row', text: 'Anzahl Trainings') do
      find('.qa-deselect-rule', match: :first, visible: :all).click
    end

    assert_selector '.qa-select-rule', visible: :all, minimum: 1
  end

  test 'the page help explains hard and soft rules' do
    use_javascript_driver
    sign_in_as :anna
    visit team_team_optimization_rules_path(teams(:tennis_club))
    find('.page-help-opener').click

    assert_selector '#page-help-modal[open]', text: 'Hart: Diese Regel darf nie verletzt werden'
    assert_text 'Lass die Regeln am Anfang so, wie sie sind'
  end
end
