# frozen_string_literal: true

# A rule that is switched on for a team, with the weight, level and tolerance the team chose.
class TeamOptimizationRule < ApplicationRecord
  LEVELS = %w[hard soft].freeze

  belongs_to :team
  belongs_to :optimization_rule

  before_validation :add_default_values, on: :create

  validates :level, inclusion: { in: LEVELS }
  validates :weight, numericality: { only_integer: true }
  validates :tolerance, numericality: { only_integer: true, greater_than_or_equal_to: 0 }, allow_nil: true
  validates :optimization_rule_id, uniqueness: { scope: :team_id }
  validate :weight_within_range
  validate :level_may_change
  validate :tolerance_only_for_rules_with_tolerance

  scope :ordered, -> { joins(:optimization_rule).merge(OptimizationRule.ordered) }

  def self.add_standard_rules(team)
    OptimizationRule.ordered.each { |rule| team.team_optimization_rules.create!(optimization_rule: rule) }
  end

  def reset_to_default
    self.level = optimization_rule.default_level
    self.weight = optimization_rule.default_weight
    self.tolerance = optimization_rule.default_tolerance
  end

  # The rule as the optimizer reads it.
  def to_constraint
    { 'name' => optimization_rule.name_id, 'level' => level, 'weight' => weight }.tap do |constraint|
      constraint['tolerance'] = tolerance if tolerance
    end
  end

  private

  def add_default_values
    return unless optimization_rule

    self.level ||= optimization_rule.default_level
    self.weight ||= optimization_rule.default_weight
    self.tolerance ||= optimization_rule.default_tolerance
  end

  def weight_within_range
    return if weight.blank? || optimization_rule.blank?
    return if weight.between?(optimization_rule.min_weight, optimization_rule.max_weight)

    errors.add(:weight, :out_of_range, min: optimization_rule.min_weight, max: optimization_rule.max_weight)
  end

  def level_may_change
    return if optimization_rule.blank? || optimization_rule.can_change_level?
    return if level == optimization_rule.default_level

    errors.add(:level, :fixed)
  end

  def tolerance_only_for_rules_with_tolerance
    return if tolerance.nil? || optimization_rule.blank? || optimization_rule.tolerance?

    errors.add(:tolerance, :not_supported)
  end
end
