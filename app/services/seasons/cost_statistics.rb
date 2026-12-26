# frozen_string_literal: true

module Seasons
  # The price of a training is shared by the members who hold a seat in it.
  class CostStatistics
    def initialize(season)
      @season = season
    end

    def cost(member)
      costs[member.id] || 0
    end

    def total
      costs.values.sum
    end

    private

    attr_reader :season

    def costs
      @costs ||= season.training_sessions.includes(:training_seats).each_with_object(Hash.new(0)) do |session, result|
        member_ids = session.training_seats.filter_map(&:team_member_id)
        member_ids.each { |member_id| result[member_id] += session.price / member_ids.size } if member_ids.any?
      end
    end
  end
end
