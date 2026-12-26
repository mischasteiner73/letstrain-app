# frozen_string_literal: true

require 'application_system_test_case'

class AbsencesTest < ApplicationSystemTestCase
  test 'an admin enters a holiday range on the absences tab of a member' do
    sign_in_as :anna
    visit team_team_member_path(teams(:tennis_club), team_members(:boris_in_tennis_club))
    find('.qa-third-level-navigation a', text: 'Sperrdaten').click

    assert_selector '.qa-absence-range', text: '20.12.2026 – 03.01.2027'

    find('.qa-desktop-action-menu .qa-new-absence').click
    fill_in 'Von', with: '01.02.2030'
    fill_in 'Bis', with: '14.02.2030'
    click_button 'Speichern'

    assert_selector '.qa-absence-range', text: '01.02.2030 – 14.02.2030'
    assert_selector '.qa-third-level-navigation .qa-active', text: 'Sperrdaten'
  end

  test 'a plain member sees the absences of others without edit actions' do
    sign_in_as :boris
    visit team_team_member_absences_path(teams(:tennis_club), team_members(:anna_in_tennis_club))

    assert_selector '.qa-absence-row', count: 1
    assert_no_selector '.qa-new-absence'
    assert_no_selector '.qa-edit-absence'
  end
end

class AbsenceEndSuggestionTest < ApplicationSystemTestCase
  test 'the end date follows the start date unless it already lies after it' do
    use_javascript_driver
    sign_in_as :anna
    visit new_team_team_member_absence_path(teams(:tennis_club), team_members(:boris_in_tennis_club))

    fill_in 'Von', with: '2030-02-01'

    assert_field 'Bis', with: '2030-02-01'

    fill_in 'Bis', with: '2030-02-14'
    fill_in 'Von', with: '2030-02-03'

    assert_field 'Bis', with: '2030-02-14'
  end
end
