# frozen_string_literal: true

require 'application_system_test_case'

class DashboardTest < ApplicationSystemTestCase
  test 'the dashboard shows my next trainings and links to the season and to me' do
    travel_to Time.zone.local(2026, 10, 1, 12) do
      seasons(:winter).state_released!
      sign_in_as :boris
      visit team_path(teams(:tennis_club))

      assert_selector '.qa-upcoming-training', text: '06.10.2026 18:00'
      assert_selector '.qa-season-link', text: 'Winter 2026/27'
      find('.qa-my-team-member-link').click

      assert_current_path team_team_member_path(teams(:tennis_club), team_members(:boris_in_tennis_club))
    end
  end

  test 'the season link leads straight to the plan' do
    travel_to Time.zone.local(2026, 10, 1, 12) do
      seasons(:winter).state_released!
      sign_in_as :boris
      visit team_path(teams(:tennis_club))
      find('.qa-season-link').click

      assert_current_path team_season_plan_path(teams(:tennis_club), seasons(:winter))
    end
  end

  test 'the dashboard links to all my trainings, which keep the member navigation' do
    travel_to Time.zone.local(2026, 10, 1, 12) do
      seasons(:winter).state_released!
      sign_in_as :boris
      visit team_path(teams(:tennis_club))
      find('.qa-all-trainings-link').click

      assert_selector '.qa-upcoming-training', text: '06.10.2026 18:00'
      assert_selector '.qa-third-level-navigation .qa-active', text: 'My trainings'
    end
  end
end
