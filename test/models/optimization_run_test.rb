# frozen_string_literal: true

require 'test_helper'
require 'turbo/broadcastable/test_helper'

class OptimizationRunTest < ActiveSupport::TestCase
  include ActiveJob::TestHelper
  include Turbo::Broadcastable::TestHelper

  test 'creating a run enqueues the optimization job' do
    run = nil

    assert_enqueued_with(job: OptimizationJob) { run = OptimizationRun.create!(season: seasons(:winter)) }
    assert_predicate run, :queued?
  end

  test 'a season has only one active run' do
    OptimizationRun.create!(season: seasons(:winter))
    second = OptimizationRun.new(season: seasons(:winter))

    assert_not second.valid?
    assert second.errors.added?(:base, :already_running)
  end

  test 'a new run is possible when the earlier one is done' do
    OptimizationRun.create!(season: seasons(:winter)).finished!

    assert_predicate OptimizationRun.new(season: seasons(:winter)), :valid?
  end

  test 'a finished run is outdated once a seat of the season changed afterwards' do
    run = OptimizationRun.create!(season: seasons(:winter), state: :finished, finished_at: 1.minute.from_now)

    assert_not_predicate run, :outdated?

    travel_to(2.minutes.from_now) do
      training_sessions(:winter_first).training_seats.first.then do |seat|
        seat.update!(pinned: !seat.pinned)
      end
    end

    assert_predicate run, :outdated?
  end

  test 'a state change refreshes the plan page of the season' do
    run = OptimizationRun.create!(season: seasons(:winter))

    assert_turbo_stream_broadcasts([seasons(:winter), :optimization]) do
      perform_enqueued_jobs(only: Turbo::Streams::BroadcastStreamJob) { run.running! }
    end
  end

  test '#active? is true while the run is queued or running only' do
    run = OptimizationRun.create!(season: seasons(:winter))

    assert_predicate run, :active?
    run.running!

    assert_predicate run, :active?
    run.finished!

    assert_not run.active?
  end
end
