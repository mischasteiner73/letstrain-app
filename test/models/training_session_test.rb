# frozen_string_literal: true

require 'test_helper'

class TrainingSessionTest < ActiveSupport::TestCase
  setup do
    @season = seasons(:winter)
  end

  test 'a session that lasts longer than 12 hours is invalid, because the series would overlap itself' do
    session = @season.training_sessions.new(starts_at: '2026-11-03 18:00', ends_at: '2027-03-03 19:00',
                                            participants: 6)

    assert_not session.valid?
    assert_equal ['darf höchstens 12 Stunden nach dem Beginn liegen'], session.errors[:ends_at]
  end

  test 'requires start and end' do
    session = @season.training_sessions.new

    assert_not session.valid?
    assert_equal %i[starts_at ends_at participants], session.errors.attribute_names
  end

  test 'the end must be after the start' do
    session = @season.training_sessions.new(starts_at: '2026-11-03 18:00', ends_at: '2026-11-03 18:00')

    assert_not session.valid?
    assert_equal ['muss nach dem Beginn liegen'], session.errors[:ends_at]
  end

  test 'the start must be within the season' do
    session = @season.training_sessions.new(starts_at: '2027-04-06 18:00', ends_at: '2027-04-06 19:00')

    assert_not session.valid?
    assert_equal ['muss innerhalb der Saison liegen'], session.errors[:starts_at]
  end

  test 'participants must be a positive whole number' do
    session = @season.training_sessions.new(starts_at: '2026-11-03 18:00', ends_at: '2026-11-03 19:00', participants: 6)

    assert_predicate session, :valid?

    [0, -2, 5.5].each do |value|
      session.participants = value

      assert_not session.valid?, "#{value} should be invalid"
    end
  end

  test 'the repeat must be a known value and defaults to single' do
    session = @season.training_sessions.new(starts_at: '2026-11-03 18:00', ends_at: '2026-11-03 19:00', participants: 6)

    assert_equal 'single', session.repeat
    assert_predicate session, :valid?

    session.repeat = 'daily'

    assert_not session.valid?
  end

  test 'creating a session creates one free seat per participant' do
    session = @season.training_sessions.create!(starts_at: '2026-11-03 18:00', ends_at: '2026-11-03 19:00',
                                                participants: 4)

    assert_equal 4, session.training_seats.free.count
  end

  test 'more participants add free seats' do
    session = training_sessions(:winter_first)
    session.update!(participants: 8)

    assert_equal 8, session.training_seats.count
    assert_equal 2, session.training_seats.assigned.count
  end

  test 'fewer participants remove free seats first and keep the assigned ones' do
    session = training_sessions(:winter_first)
    session.update!(participants: 3)

    assert_equal 3, session.training_seats.count
    assert_equal 2, session.training_seats.assigned.count
  end

  test 'fewer participants than assigned seats remove assigned seats as a last resort' do
    session = training_sessions(:winter_first)
    session.update!(participants: 1)

    assert_equal 1, session.training_seats.count
    assert_equal 1, session.training_seats.assigned.count
  end

  test 'destroying a session destroys its seats' do
    assert_difference 'TrainingSeat.count', -6 do
      training_sessions(:winter_first).destroy!
    end
  end
end
