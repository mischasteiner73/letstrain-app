# frozen_string_literal: true

class TrainingSession < ApplicationRecord
  REPEATS = %w[single weekly biweekly].freeze
  MAX_DURATION = 12.hours

  belongs_to :season
  has_many :training_seats, dependent: :destroy

  # only used when creating, to generate the whole series at once
  attribute :repeat, :string, default: 'single'

  validates :starts_at, :ends_at, presence: true
  validates :participants, presence: true, numericality: { only_integer: true, greater_than: 0, allow_nil: true }
  validates :price, numericality: { greater_than_or_equal_to: 0, less_than: 100_000 }
  validates :repeat, inclusion: { in: REPEATS }
  validate :ends_at_after_starts_at
  validate :ends_at_within_a_day
  validate :within_season

  after_save :sync_seats, if: :saved_change_to_participants?

  scope :chronological, -> { order(:starts_at) }

  private

  def sync_seats
    difference = participants - training_seats.count
    if difference.positive?
      difference.times { training_seats.create! }
    else
      remove_seats(-difference)
    end
  end

  # Free seats go first, assigned seats only when there are not enough free ones.
  def remove_seats(amount)
    free = training_seats.free.order(id: :desc).limit(amount).to_a
    assigned = training_seats.assigned.order(id: :desc).limit(amount - free.size).to_a
    (free + assigned).each(&:destroy!)
  end

  def ends_at_after_starts_at
    return if starts_at.blank? || ends_at.blank? || ends_at > starts_at

    errors.add(:ends_at, :after_start)
  end

  # Sessions of a series copy this length, and overlapping sessions can never be planned together.
  def ends_at_within_a_day
    return if starts_at.blank? || ends_at.blank? || ends_at - starts_at <= MAX_DURATION

    errors.add(:ends_at, :too_long)
  end

  def within_season
    return if starts_at.blank? || season.blank? || season_range.nil?

    errors.add(:starts_at, :within_season) unless season_range.cover?(starts_at.to_date)
  end

  def season_range
    return if season.starts_on.blank? || season.ends_on.blank?

    season.starts_on..season.ends_on
  end
end
