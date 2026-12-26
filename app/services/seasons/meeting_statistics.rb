# frozen_string_literal: true

module Seasons
  # Counts how often two members share a training in the current plan of a season.
  class MeetingStatistics
    Summary = Struct.new(:never_met, :minimum, :maximum, :average, keyword_init: true)

    def initialize(season)
      @season = season
    end

    def members
      @members ||= TeamMember.where(id: seats_by_session.values.flatten).includes(:user).sort_by do |member|
        [member.lastname.to_s.downcase, member.firstname.to_s.downcase]
      end
    end

    # How often the two members share a training, 0 if they never do.
    def meetings(member, other)
      counts[pair_key(member.id, other.id)] || 0
    end

    def sessions_played(member)
      played[member.id] || 0
    end

    def never_met_with(member)
      members.reject { |other| other == member || meetings(member, other).positive? }
    end

    def summary
      values = members.combination(2).map { |member, other| meetings(member, other) }
      return Summary.new(never_met: 0, minimum: 0, maximum: 0, average: 0.0) if values.empty?

      Summary.new(never_met: values.count(0), minimum: values.min, maximum: values.max,
                  average: (values.sum / values.size.to_f).round(1))
    end

    private

    attr_reader :season

    def seats_by_session
      @seats_by_session ||= TrainingSeat.assigned.joins(:training_session)
                                        .where(training_sessions: { season_id: season.id })
                                        .group_by(&:training_session_id)
                                        .transform_values { |seats| seats.map(&:team_member_id) }
    end

    def counts
      @counts ||= seats_by_session.values.each_with_object(Hash.new(0)) do |member_ids, result|
        member_ids.combination(2) { |a, b| result[pair_key(a, b)] += 1 }
      end
    end

    def played
      @played ||= seats_by_session.values.flatten.tally
    end

    def pair_key(first, second)
      [first, second].minmax
    end
  end
end
