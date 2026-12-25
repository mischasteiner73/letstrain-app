# frozen_string_literal: true

require 'application_system_test_case'

class TeamMemberPlayModeTest < ApplicationSystemTestCase
  test 'the admin switches a member from percentage to a minimum and maximum of trainings' do
    use_javascript_driver
    sign_in_as :anna
    visit edit_team_team_member_path(teams(:tennis_club), team_members(:boris_in_tennis_club))

    assert_field 'Spielanteil', with: '100'
    assert_no_field 'Mindestanzahl Trainings'

    select 'Minimum und Maximum Trainings', from: 'Spielanteil angeben als'
    fill_in 'Mindestanzahl Trainings', with: '2'
    fill_in 'Höchstanzahl Trainings', with: '3'
    click_button 'Speichern'

    assert_selector '.qa-team-member-play', text: '2 bis 3 Trainings'
  end
end
