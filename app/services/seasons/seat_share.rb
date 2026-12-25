# frozen_string_literal: true

module Seasons
  # Calculates how many trainings members with a play percentage can expect in a season.
  # Members with a fixed range take their minimum or maximum off the seats first. The rest is shared
  # in proportion to the percentages: the lower bound from what is left when the fixed members take
  # their maximum, the upper bound from what is left when they take their minimum.
  class SeatShare
    def initialize(season)
      @season = season
    end

    # { min:, max: } in trainings, nil for members with a fixed range
    def for_member(member)
      return unless member.play_mode_percentage? && total_percentage.positive?

      share = member.play_percentage / total_percentage.to_f
      { min: (pool_min * share).floor, max: (pool_max * share).ceil }
    end

    private

    attr_reader :season

    def members
      @members ||= season.team.team_members.to_a
    end

    def fixed_members
      members.select(&:play_mode_range?)
    end

    def total_seats
      @total_seats ||= season.training_sessions.sum(:participants)
    end

    def pool_min
      [total_seats - fixed_members.sum(&:maximum_trainings), 0].max
    end

    def pool_max
      [total_seats - fixed_members.sum(&:minimum_trainings), 0].max
    end

    def total_percentage
      @total_percentage ||= members.select(&:play_mode_percentage?).sum(&:play_percentage)
    end
  end
end
