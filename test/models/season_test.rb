# frozen_string_literal: true

require 'test_helper'

class SeasonTest < ActiveSupport::TestCase
  test 'requires name, start and end' do
    season = teams(:tennis_club).seasons.new

    assert_not season.valid?
    assert_equal %i[name starts_on ends_on absence_deadline], season.errors.attribute_names
  end

  test 'the end must not be before the start' do
    season = teams(:tennis_club).seasons.new(name: 'X', absence_deadline: '2026-01-01',
                                             starts_on: '2026-10-02',
                                             ends_on: '2026-10-01')

    assert_not season.valid?
    assert_equal ['muss am oder nach dem Beginn liegen'], season.errors[:ends_on]
  end

  test 'a one day season is valid' do
    assert_predicate teams(:tennis_club).seasons.new(name: 'X', absence_deadline: '2026-01-01',
                                                     starts_on: '2027-06-01', ends_on: '2027-06-01'),
                     :valid?
  end

  test 'seasons of a team must not overlap' do
    winter = seasons(:winter)
    overlapping = teams(:tennis_club).seasons.new(name: 'X', absence_deadline: '2026-01-01',
                                                  starts_on: winter.ends_on,
                                                  ends_on: winter.ends_on + 30)

    assert_not overlapping.valid?
    assert_equal ['überschneidet sich mit der Saison Winter 2026/27'], overlapping.errors[:starts_on]
  end

  test 'a season enclosing another one overlaps' do
    season = teams(:tennis_club).seasons.new(name: 'X', absence_deadline: '2026-01-01',
                                             starts_on: '2026-01-01',
                                             ends_on: '2027-12-31')

    assert_not season.valid?
    assert_includes season.errors.details[:starts_on].pluck(:error), :overlaps
  end

  test 'adjacent seasons, seasons of other teams and the season itself are fine' do
    winter = seasons(:winter)

    next_season = teams(:tennis_club).seasons.new(name: 'X', absence_deadline: '2026-01-01',
                                                  starts_on: winter.ends_on + 1,
                                                  ends_on: winter.ends_on + 90)

    assert_predicate next_season, :valid?
    assert_predicate seasons(:other_season), :valid?
    assert_predicate winter, :valid?
  end

  test 'a season whose deadline is within a week gets no extra reminder after the announcement' do
    near = teams(:tennis_club).seasons.create!(name: 'X', starts_on: '2030-01-01', ends_on: '2030-02-01',
                                               absence_deadline: Date.current + 3.days,
                                               send_absence_reminder_mails: true)
    far = teams(:tennis_club).seasons.create!(name: 'Y', starts_on: '2031-01-01', ends_on: '2031-02-01',
                                              absence_deadline: Date.current + 30.days,
                                              send_absence_reminder_mails: true)

    assert_not_nil near.absence_reminder_sent_at
    assert_nil far.absence_reminder_sent_at
  end

  test '#changed_since?, is true once a seat of the season changed' do
    season = seasons(:winter)
    time = 1.minute.from_now

    assert_not season.changed_since?(time)

    travel_to(2.minutes.from_now) do
      training_sessions(:winter_first).training_seats.first.then do |seat|
        seat.update!(pinned: !seat.pinned)
      end
    end

    assert season.changed_since?(time)
  end

  test 'a season is locked by default and a released one takes no new solve run' do
    season = seasons(:winter)

    assert_predicate season, :state_locked?

    season.state_released!

    assert_not season.optimization_runs.new(kind: :solve).valid?
    assert_predicate season.optimization_runs.new(kind: :evaluate), :valid?
  end
end
