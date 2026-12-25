# frozen_string_literal: true

class OptimizationRun < ApplicationRecord
  belongs_to :season
  has_many :constraint_violations, dependent: :destroy

  enum :state, {
    queued: 'queued',
    running: 'running',
    finished: 'finished',
    failed: 'failed'
  }, default: :queued

  # solve makes a new plan, evaluate only checks the plan as it is
  enum :kind, { solve: 'solve', evaluate: 'evaluate' }, default: :solve, prefix: :kind

  validate :no_other_active_run, on: :create
  validate :season_not_released, on: :create, if: :kind_solve?

  after_create_commit :enqueue
  after_commit :refresh_plan_page

  scope :active, -> { where(state: %w[queued running]) }
  scope :latest_first, -> { order(id: :desc) }

  def active?
    queued? || running?
  end

  # Something in the season changed after this run, so its violations are no longer true.
  def outdated?
    finished? && season.changed_since?(finished_at)
  end

  private

  def enqueue
    OptimizationJob.perform_later(self)
  end

  # Everybody looking at the plan of the season gets the new state.
  def refresh_plan_page
    Turbo::StreamsChannel.broadcast_refresh_later_to(season, :optimization)
  end

  def season_not_released
    errors.add(:base, :season_released) if season&.state_released?
  end

  def no_other_active_run
    errors.add(:base, :already_running) if season && season.optimization_runs.active.exists?
  end
end
