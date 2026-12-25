# frozen_string_literal: true

require 'application_system_test_case'

class ChangeRequestsTest < ApplicationSystemTestCase
  setup do
    @team = teams(:tennis_club)
    seasons(:winter).state_released!
  end

  test 'anna hands a training over to carla' do
    travel_to Time.zone.local(2026, 10, 1, 12) do
      sign_in_as :anna
      visit team_team_member_upcoming_trainings_path(@team, team_members(:anna_in_tennis_club))
      find('.qa-handover-training', match: :first, visible: :all).click
      select 'Carla Weber', from: 'Abgeben an'
      click_button 'Anfrage senden'

      assert_selector '.qa-change-request-state', text: 'Offen'
    end
  end

  test 'carla accepts an open request and the seat is hers' do
    travel_to Time.zone.local(2026, 10, 1, 12) do
      request = ChangeRequest.create!(requester_seat: training_seats(:winter_first_boris),
                                      counterpart: team_members(:carla_in_tennis_club))
      sign_in_as :carla
      visit team_team_member_change_requests_path(@team, team_members(:carla_in_tennis_club))
      find('.qa-desktop-action-menu .qa-accept-change-request').click

      assert_selector '.qa-change-request-state', text: 'Angenommen'
      assert_equal team_members(:carla_in_tennis_club), request.requester_seat.reload.team_member
    end
  end
end
