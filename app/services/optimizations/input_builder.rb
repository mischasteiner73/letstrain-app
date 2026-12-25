# frozen_string_literal: true

module Optimizations
  # Writes the YAML job the Let's Train optimizer reads: the members with their seat range, the trainings,
  # the absences, the seats and the rules of the team. Seats given by hand are pinned.
  class InputBuilder
    TIME_FORMAT = '%Y-%m-%dT%H:%M:%S'

    def initialize(season, time_limit_seconds: Rails.configuration.x.optimizer.time_limit_seconds)
      @season = season
      @time_limit_seconds = time_limit_seconds
    end

    def yaml
      YAML.dump(
        'persons' => persons,
        'trainingSessions' => sessions.map { |session| training_session(session) },
        'unavailabilities' => unavailabilities,
        'trainingSeats' => sessions.flat_map(&:training_seats).sort_by(&:id).map { |seat| training_seat(seat) },
        'constraints' => constraints,
        'solver' => { 'timeLimitSeconds' => time_limit_seconds }
      )
    end

    private

    attr_reader :season, :time_limit_seconds

    # Only the rules the team switched on; the optimizer disables every rule that is not listed.
    def constraints
      season.team.team_optimization_rules.ordered.map(&:to_constraint)
    end

    def members
      @members ||= season.team.team_members.includes(:absences).order(:id).to_a
    end

    def sessions
      @sessions ||= season.training_sessions.chronological.includes(:training_seats).to_a
    end

    def seat_share
      @seat_share ||= Seasons::SeatShare.new(season)
    end

    def persons
      members.map do |member|
        minimum, maximum = seat_range(member)
        { 'id' => member.id, 'name' => member.decorate.full_name, 'minimumSeats' => minimum,
          'maximumSeats' => maximum }
      end
    end

    def seat_range(member)
      return [member.minimum_trainings, member.maximum_trainings] if member.play_mode_range?

      share = seat_share.for_member(member)
      share ? [share[:min], share[:max]] : [0, sessions.sum(&:participants)]
    end

    def training_session(session)
      { 'id' => session.id, 'startsAt' => session.starts_at.strftime(TIME_FORMAT),
        'endsAt' => session.ends_at.strftime(TIME_FORMAT) }
    end

    def unavailabilities
      members.flat_map(&:absences).select { |absence| in_season?(absence) }.sort_by(&:id).map do |absence|
        { 'id' => absence.id, 'personId' => absence.team_member_id,
          'startsAt' => absence.starts_on.beginning_of_day.strftime(TIME_FORMAT),
          'endsAt' => (absence.ends_on + 1.day).beginning_of_day.strftime(TIME_FORMAT) }
      end
    end

    def in_season?(absence)
      absence.starts_on <= season.ends_on && absence.ends_on >= season.starts_on
    end

    def training_seat(seat)
      { 'id' => seat.id, 'trainingSessionId' => seat.training_session_id, 'personId' => seat.team_member_id,
        'pinned' => seat.pinned }
    end
  end
end
