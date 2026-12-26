# frozen_string_literal: true

require 'test_helper'

class OptimizationRunComponentTest < ViewComponent::TestCase
  setup do
    @season = seasons(:winter)
  end

  test 'renders nothing without a run' do
    render_inline(OptimizationRunComponent.new(run: nil))

    assert_no_selector '.qa-optimization-run'
  end

  test 'shows a run that is still working' do
    render_inline(OptimizationRunComponent.new(run: OptimizationRun.create!(season: @season, state: :running)))

    assert_selector '.qa-optimization-run-running .qa-notice-box'
    assert_no_selector '.qa-optimization-score'
  end

  test 'shows the score and the amount of violations per level' do
    run = OptimizationRun.create!(season: @season, state: :finished, score: '0hard/0medium/-3soft', feasible: true)
    2.times { run.constraint_violations.create!(constraint_name: 'seatsPerPerson', level: 'soft', score: 1) }
    render_inline(OptimizationRunComponent.new(run:))

    assert_selector '.qa-optimization-score', text: '0hard/0medium/-3soft'
    assert_selector '.qa-optimization-counts .qa-count-soft + div', text: '2'
  end

  test 'groups the violations by rule with the date and the member of each' do
    run = OptimizationRun.create!(season: @season, state: :finished, score: '0hard/0medium/-4soft', feasible: true)
    run.constraint_violations.create!(constraint_name: 'seatsPerPerson', level: 'soft', score: 3,
                                      team_member: team_members(:anna_in_tennis_club),
                                      training_session: training_sessions(:winter_first))
    run.constraint_violations.create!(constraint_name: 'seatsPerPerson', level: 'soft', score: 1)
    render_inline(OptimizationRunComponent.new(run:))

    assert_selector '.qa-optimization-violation', count: 1
    assert_selector '.qa-optimization-violation summary', text: 'Trainings pro Mitglied (2)'
    assert_selector '.qa-optimization-violation summary', text: 'S 4'
    assert_selector '.qa-optimization-violation .qa-violation', text: '06.10.2026', visible: :all
    assert_selector '.qa-optimization-violation .qa-violation', text: 'Anna Meier', visible: :all
  end

  test 'shows with whom a pair rule was broken and how often they met against the target' do
    run = OptimizationRun.create!(season: @season, state: :finished, score: '0hard/0medium/-1soft', feasible: true)
    run.constraint_violations.create!(constraint_name: 'playWithEverybody', level: 'soft', score: 1,
                                      team_member: team_members(:anna_in_tennis_club),
                                      details: { partnerId: team_members(:boris_in_tennis_club).id.to_s,
                                                 min: '1', max: '2', value: '4' })
    render_inline(OptimizationRunComponent.new(run:))

    assert_selector '.qa-violation-details', text: 'Soll 1–2', visible: :all
    assert_selector '.qa-violation-details', text: ': 4 (', visible: :all
  end

  test 'counts down the time limit while a plan is calculated' do
    run = OptimizationRun.create!(season: @season, state: :running, started_at: 20.seconds.ago)
    render_inline(OptimizationRunComponent.new(run:))

    limit = Rails.configuration.x.optimizer.time_limit_seconds

    assert_selector '.qa-countdown', text: /\A(#{limit - 20}|#{limit - 21}) s\z/
  end

  test 'shows no countdown while a plan is only validated' do
    run = OptimizationRun.create!(season: @season, state: :running, kind: :evaluate, started_at: Time.current)
    render_inline(OptimizationRunComponent.new(run:))

    assert_no_selector '.qa-countdown'
  end

  test 'shows in which month a person held too few or too many seats against the target' do
    run = OptimizationRun.create!(season: @season, state: :finished, score: '0hard/0medium/-1soft', feasible: true)
    run.constraint_violations.create!(constraint_name: 'spreadOverSeason', level: 'soft', score: 1,
                                      team_member: team_members(:anna_in_tennis_club),
                                      details: { month: '2027-01', min: '1', max: '2', value: '4' })
    render_inline(OptimizationRunComponent.new(run:))

    assert_selector '.qa-optimization-violation summary', text: 'Über die Saison verteilen (1)'
    assert_selector '.qa-violation-details', text: 'Januar 2027: 4 (Soll 1–2)', visible: :all
  end

  test 'offers the validation hidden until the plan changed' do
    run = OptimizationRun.create!(season: @season, state: :finished, finished_at: 1.minute.from_now, feasible: true)
    render_inline(OptimizationRunComponent.new(run:, can_evaluate: true))

    assert_selector '.qa-plan-changed.hidden .qa-validate-plan', visible: :all
  end

  test 'shows the validation when the plan changed after the run' do
    run = OptimizationRun.create!(season: @season, state: :finished, finished_at: 1.minute.from_now, feasible: true)
    travel_to(2.minutes.from_now) do
      training_sessions(:winter_first).training_seats.first.then do |seat|
        seat.update!(pinned: !seat.pinned)
      end
    end
    render_inline(OptimizationRunComponent.new(run:, can_evaluate: true))

    assert_selector '.qa-plan-changed .qa-validate-plan'
    assert_no_selector '.qa-plan-changed.hidden'
  end

  test 'offers no validation to somebody who may not generate' do
    run = OptimizationRun.create!(season: @season, state: :finished, finished_at: 1.minute.from_now, feasible: true)
    render_inline(OptimizationRunComponent.new(run:))

    assert_no_selector '.qa-validate-plan', visible: :all
  end

  test 'shows a finished run that breaks hard rules as an alert' do
    run = OptimizationRun.create!(season: @season, state: :finished, score: '-1hard/0medium/0soft', feasible: false)
    render_inline(OptimizationRunComponent.new(run:))

    assert_selector '.qa-optimization-run-finished .qa-alert-box'
  end

  test 'shows a failed run as an alert with the error' do
    run = OptimizationRun.create!(season: @season, state: :failed, error: 'invalid input')
    render_inline(OptimizationRunComponent.new(run:))

    assert_selector '.qa-optimization-run-failed .qa-alert-box'
    assert_text 'invalid input'
  end
end
