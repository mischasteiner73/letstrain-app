# frozen_string_literal: true

require 'test_helper'

module TrainingSessions
  class SeriesTest < ActiveSupport::TestCase
    setup do
      @season = Season.new(team: teams(:tennis_club), name: 'Kurz', starts_on: '2027-01-01', ends_on: '2027-01-31')
    end

    test 'a single session stays alone' do
      assert_equal 1, sessions('single').size
    end

    test 'weekly creates a session each week until the end of the season' do
      result = sessions('weekly')

      assert_equal(%w[2027-01-05 2027-01-12 2027-01-19 2027-01-26], result.map { |s| s.starts_at.to_date.to_s })
      assert(result.all? { |s| s.ends_at - s.starts_at == 90.minutes })
      assert_equal [4], result.map(&:participants).uniq
    end

    test 'biweekly creates a session every second week' do
      assert_equal(%w[2027-01-05 2027-01-19], sessions('biweekly').map { |s| s.starts_at.to_date.to_s })
    end

    test 'the wall clock time stays the same over the daylight saving change' do
      @season.assign_attributes(starts_on: '2027-03-01', ends_on: '2027-04-15')
      result = sessions('weekly', '2027-03-23 18:00', '2027-03-23 19:30')

      assert_equal ['18:00'], result.map { |s| s.starts_at.strftime('%H:%M') }.uniq
      assert_equal(3, result.count { |s| s.starts_at.to_date > Date.new(2027, 3, 27) })
    end

    private

    def sessions(repeat, starts_at = '2027-01-05 18:00', ends_at = '2027-01-05 19:30')
      session = @season.training_sessions.new(starts_at:, ends_at:, repeat:, participants: 4)
      Series.new(session).sessions
    end
  end
end
