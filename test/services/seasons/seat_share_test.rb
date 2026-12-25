# frozen_string_literal: true

require 'test_helper'

module Seasons
  class SeatShareTest < ActiveSupport::TestCase
    setup do
      @season = seasons(:winter)
      @anna = team_members(:anna_in_tennis_club)
      @boris = team_members(:boris_in_tennis_club)
      @season.team.team_members.each { |member| member.update!(play_mode: 'percentage', play_percentage: 100) }
    end

    test '#for_member, shares the seats in proportion to the percentages' do
      @anna.update!(play_percentage: 50)
      share = SeatShare.new(Season.find(@season.id))

      # 12 seats over 50 + 3 * 100 percent
      assert_equal({ min: 1, max: 2 }, share.for_member(@anna))
      assert_equal({ min: 3, max: 4 }, share.for_member(@boris))
    end

    test '#for_member, takes the range of fixed members off the seats and has none for them' do
      @boris.update!(play_mode: 'range', minimum_trainings: 2, maximum_trainings: 4)
      share = SeatShare.new(Season.find(@season.id))

      # 8 to 10 seats are left for 3 members
      assert_nil share.for_member(@boris)
      assert_equal({ min: 2, max: 4 }, share.for_member(@anna))
    end
  end
end
