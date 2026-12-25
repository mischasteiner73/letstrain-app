# frozen_string_literal: true

# A rule of the optimizer, the same for every team. Teams switch rules on with a TeamOptimizationRule.
class OptimizationRule < ApplicationRecord
  has_many :team_optimization_rules, dependent: :destroy

  enum :default_level, { hard: 'hard', soft: 'soft' }, prefix: :default_level

  validates :name_id, :min_weight, :max_weight, :default_weight, :default_level, presence: true
  validates :name_id, uniqueness: true
  validates :min_weight, :max_weight, :default_weight, numericality: { only_integer: true }
  validates :default_tolerance, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true

  scope :ordered, -> { order(:order_no) }

  # Only some rules know a tolerance.
  def tolerance?
    default_tolerance.present?
  end
end
