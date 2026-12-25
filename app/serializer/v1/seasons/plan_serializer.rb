# frozen_string_literal: true

module V1
  module Seasons
    class PlanSerializer
      def self.seat(seat)
        { id: seat.id, training_session_id: seat.training_session_id, team_member_id: seat.team_member_id,
          pinned: seat.pinned }
      end

      def initialize(season, current_user)
        @season = season
        @current_user = current_user
      end

      def serialize
        {
          season: season.slice(:id, :name).merge(starts_on: season.starts_on.iso8601, ends_on: season.ends_on.iso8601),
          training_sessions:,
          members:,
          seats:,
          policies: { seats: { update: season.team.admin?(current_user) } }
        }
      end

      private

      attr_reader :season, :current_user

      def sessions
        @sessions ||= season.training_sessions.chronological.includes(:training_seats).to_a
      end

      def training_sessions
        sessions.map do |session|
          { id: session.id, date: session.starts_at.to_date.iso8601, time: session.starts_at.strftime('%H:%M'),
            participants: session.participants }
        end
      end

      def members
        season.team.team_members.includes(:absences).order(:lastname, :firstname).map do |member|
          { id: member.id, full_name: member.decorate.full_name, play: member.decorate.display_play,
            expected_trainings: seat_share.for_member(member), absences: absences(member) }
        end
      end

      def seat_share
        @seat_share ||= ::Seasons::SeatShare.new(season)
      end

      def absences(member)
        member.absences.select { |absence| overlaps_season?(absence) }.map do |absence|
          { starts_on: absence.starts_on.iso8601, ends_on: absence.ends_on.iso8601 }
        end
      end

      def overlaps_season?(absence)
        absence.starts_on <= season.ends_on && absence.ends_on >= season.starts_on
      end

      def seats
        sessions.flat_map(&:training_seats).sort_by(&:id).map { |seat| self.class.seat(seat) }
      end
    end
  end
end
