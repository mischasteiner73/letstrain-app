# frozen_string_literal: true

require 'test_helper'

# Boris is an admin of "other_team", so he passes every team check there. Whatever he reaches with the ids of
# "tennis_club" through his own team must not be found.
class TenancyTest < ActionDispatch::IntegrationTest
  setup do
    @own = teams(:other_team)
    @club = teams(:tennis_club)
    @season = seasons(:winter)
    @member = team_members(:carla_in_tennis_club)
    @boris = team_members(:boris_in_tennis_club)
    @absence = absences(:boris_holiday)
    @rule = team_optimization_rules(:tennis_club_person_unavailable)
  end

  test 'seasons of another team are not found' do
    assert_not_found :get, team_season_path(@own, @season)
    assert_not_found :get, edit_team_season_path(@own, @season)
    assert_not_found :patch, team_season_path(@own, @season), params: { season: { name: 'Hijacked' } }
    assert_equal 'Winter 2026/27', @season.reload.name
  end

  test 'a season of another team is not deleted' do
    assert_no_difference 'Season.count' do
      assert_not_found :delete, team_season_path(@own, @season)
    end
  end

  test 'plan, release and optimization runs of another team are not found' do
    assert_not_found :get, team_season_plan_path(@own, @season)
    assert_not_found :post, team_season_release_path(@own, @season)
    assert_predicate @season.reload, :state_locked?

    assert_no_difference 'OptimizationRun.count' do
      assert_not_found :post, team_season_optimization_runs_path(@own, @season)
    end
  end

  test 'training sessions of another team are not found' do
    session = training_sessions(:winter_first)

    assert_not_found :get, team_season_training_sessions_path(@own, @season)
    assert_not_found :get, edit_team_season_training_session_path(@own, seasons(:other_season), session)

    assert_no_difference 'TrainingSession.count' do
      assert_not_found :delete, team_season_training_session_path(@own, seasons(:other_season), session)
    end
  end

  test 'members of another team are not found' do
    assert_not_found :get, team_team_member_path(@own, @member)
    assert_not_found :post, team_team_member_invitation_path(@own, @member)

    assert_no_difference 'TeamMember.count' do
      assert_not_found :delete, team_team_member_path(@own, @member)
    end
  end

  test 'absences, trainings and change requests of a member of another team are not found' do
    assert_not_found :get, team_team_member_absences_path(@own, @boris)
    assert_not_found :get, edit_team_team_member_absence_path(@own, @boris, @absence)
    assert_not_found :get, team_team_member_upcoming_trainings_path(@own, @boris)
    assert_not_found :get, team_team_member_change_requests_path(@own, @boris)
  end

  test 'an absence cannot be reached through another member of the same team' do
    assert_not_found :get, edit_team_team_member_absence_path(@club, @member, @absence), user: :carla
  end

  test 'optimization rules of another team are not found' do
    assert_not_found :get, team_team_optimization_rule_path(@own, @rule)

    assert_no_difference 'TeamOptimizationRule.count' do
      assert_not_found :delete, team_team_optimization_rule_path(@own, @rule)
    end
  end

  test 'the team itself is not found for outsiders' do
    assert_not_found :get, team_path(@club), user: :dora
    assert_not_found :get, edit_team_path(@club), user: :dora
    assert_not_found :get, team_team_members_path(@club), user: :dora
  end

  test 'the plan api hides other teams from outsiders' do
    assert_not_found :get, v1_season_path(@season), user: :dora, as: :json
    seat = training_seats(:winter_first_free_a)
    params = { training_seat: { team_member_id: @member.id } }

    assert_not_found :patch, v1_training_seat_path(seat), user: :dora, as: :json, params:
  end

  test 'a request cannot be made towards a member of another team' do
    @season.state_released!
    travel_to Time.zone.local(2026, 10, 1, 12)
    sign_in users(:boris)

    assert_no_difference 'ChangeRequest.count' do
      post team_team_member_change_requests_path(@club, @boris),
           params: { requester_seat_id: training_seats(:winter_first_boris).id,
                     change_request: { counterpart_id: team_members(:boris_in_other_team).id } }
    end
    assert_response :unprocessable_content
  end

  private

  # A rendered 404 does not keep the session, so every request signs in again.
  def assert_not_found(verb, path, user: :boris, **)
    sign_in users(user)
    public_send(verb, path, **)

    assert_response :not_found
  end
end
