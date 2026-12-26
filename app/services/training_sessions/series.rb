# frozen_string_literal: true

module TrainingSessions
  # Expands a training session into its weekly or biweekly repetitions until the end of the season.
  class Series
    INTERVALS = { 'weekly' => 1.week, 'biweekly' => 2.weeks }.freeze

    def initialize(training_session)
      @training_session = training_session
    end

    def sessions
      interval = INTERVALS[training_session.repeat]
      return [training_session] unless interval

      [training_session] + repetitions(interval)
    end

    private

    attr_reader :training_session

    def repetitions(interval)
      start_times(interval).map { |starts_at| build(starts_at) }
    end

    def start_times(interval)
      (1..).lazy
           .map { |n| training_session.starts_at + (interval * n) }
           .take_while { |starts_at| starts_at.to_date <= training_session.season.ends_on }
           .to_a
    end

    def build(starts_at)
      duration = training_session.ends_at - training_session.starts_at
      training_session.season.training_sessions.new(starts_at:, ends_at: starts_at + duration,
                                                    participants: training_session.participants,
                                                    price: training_session.price)
    end
  end
end
