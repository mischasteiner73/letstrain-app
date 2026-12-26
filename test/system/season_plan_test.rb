# frozen_string_literal: true

require 'application_system_test_case'

class SeasonPlanTest < ApplicationSystemTestCase
  include ActiveJob::TestHelper

  setup do
    @session = training_sessions(:winter_second)
    @boris = team_members(:boris_in_tennis_club)
  end

  test 'the admin clicks a cell to give a member a seat' do
    use_javascript_driver
    sign_in_as :anna
    visit team_season_plan_path(teams(:tennis_club), seasons(:winter))

    assert_selector ".qa-free-seats-cell-#{@session.id} .qa-free-seat", text: '6'
    find(".qa-cell-#{@boris.id}-#{@session.id}").click

    assert_selector ".qa-cell-#{@boris.id}-#{@session.id} .qa-seat"
    assert_selector ".qa-free-seats-cell-#{@session.id} .qa-free-seat", text: '5'
    assert_equal 1, @session.training_seats.where(team_member: @boris).count
  end

  test 'the admin clicks a filled cell to free the seat again' do
    use_javascript_driver
    sign_in_as :anna
    @session.training_seats.free.first.update!(team_member: @boris)
    visit team_season_plan_path(teams(:tennis_club), seasons(:winter))

    find(".qa-cell-#{@boris.id}-#{@session.id}").click

    assert_no_selector ".qa-cell-#{@boris.id}-#{@session.id} .qa-seat"
    assert_equal 0, @session.training_seats.where(team_member: @boris).count
  end

  test 'the admin closes and opens the violations window' do
    use_javascript_driver
    OptimizationRun.create!(season: seasons(:winter), state: :finished, finished_at: Time.current, feasible: true)
    sign_in_as :anna
    visit team_season_plan_path(teams(:tennis_club), seasons(:winter))

    assert_selector '.qa-optimization-run'
    find('.qa-close-drawer').click

    assert_no_selector '.qa-optimization-run'
    find('.qa-toggle-drawer').click

    assert_selector '.qa-optimization-run'
  end

  test 'the countdown of a running calculation ticks down' do
    use_javascript_driver
    OptimizationRun.create!(season: seasons(:winter), state: :running, started_at: Time.current)
    sign_in_as :anna
    visit team_season_plan_path(teams(:tennis_club), seasons(:winter))

    first = find('.qa-countdown').text.to_i

    assert_no_selector '.qa-countdown', exact_text: "#{first} s", wait: 5
    assert_operator find('.qa-countdown').text.to_i, :<, first
  end

  test 'changing a seat offers to validate the plan, which makes a validation run' do
    use_javascript_driver
    OptimizationRun.create!(season: seasons(:winter), state: :finished, finished_at: Time.current, feasible: true)
    sign_in_as :anna
    visit team_season_plan_path(teams(:tennis_club), seasons(:winter))

    assert_selector '.qa-plan-changed', visible: :hidden
    find(".qa-cell-#{@boris.id}-#{@session.id}").click

    assert_selector '.qa-plan-changed .qa-validate-plan'
    assert_enqueued_jobs 1, only: OptimizationJob do
      find('.qa-validate-plan').click

      assert_selector '.qa-optimization-run-queued'
    end
    assert_predicate seasons(:winter).optimization_runs.latest_first.first, :kind_evaluate?
  end

  test 'a plain member sees the plan but cannot change seats' do
    use_javascript_driver
    seasons(:winter).state_released!
    sign_in_as :boris
    visit team_season_plan_path(teams(:tennis_club), seasons(:winter))

    assert_selector ".qa-free-seats-cell-#{@session.id} .qa-free-seat", text: '6'
    find(".qa-cell-#{@boris.id}-#{@session.id}").click

    assert_no_selector ".qa-cell-#{@boris.id}-#{@session.id} .qa-seat"
  end

  test 'the admin generates a plan that keeps the seats given by hand' do
    skip 'optimizer jar is not built' unless File.exist?(Rails.configuration.x.optimizer.jar_path)
    Rails.configuration.x.optimizer.time_limit_seconds = 2
    use_javascript_driver
    sign_in_as :anna
    visit team_season_plan_path(teams(:tennis_club), seasons(:winter))

    find('.qa-generate-plan').click

    assert_selector '.qa-optimization-run-queued'
    perform_enqueued_jobs
    visit team_season_plan_path(teams(:tennis_club), seasons(:winter))

    assert_selector '.qa-optimization-run-finished'
    assert_selector '.qa-seat-pinned', count: 2
    assert_selector '.qa-seat', count: 8
  end
end
