# frozen_string_literal: true

# One broken rule of an optimization run, as the optimizer reports it.
class ConstraintViolation < ApplicationRecord
  LEVELS = %w[hard medium soft].freeze

  belongs_to :optimization_run
  belongs_to :team_member, optional: true
  belongs_to :training_session, optional: true
  belongs_to :training_seat, optional: true

  validates :constraint_name, presence: true
  validates :level, inclusion: { in: LEVELS }

  scope :by_severity, lambda {
    order(Arel.sql("array_position(ARRAY['hard','medium','soft'], level)"), :constraint_name, :id)
  }
end
