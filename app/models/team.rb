# frozen_string_literal: true

class Team < ApplicationRecord
  belongs_to :user

  has_many :team_members, dependent: :destroy
  has_many :seasons, dependent: :destroy
  has_many :team_optimization_rules, dependent: :destroy

  before_validation :initialize_url_identifier
  after_create :create_owner_member!
  after_create { TeamOptimizationRule.add_standard_rules(self) }
  after_create_commit { AdminMailer.team_created(self).deliver_later }

  validates :name, presence: true
  validates :url_identifier, presence: true, uniqueness: true

  scope :for_user, lambda { |user|
    user.role_admin? ? all : where(id: TeamMember.where(user:).select(:team_id))
  }

  # The running season, or else the next one that starts.
  def current_or_upcoming_season
    seasons.where(ends_on: Date.current..).order(:starts_on).first
  end

  def to_param
    url_identifier
  end

  def member?(other_user)
    team_members.exists?(user: other_user)
  end

  def owner?(other_user)
    user == other_user
  end

  # Whether the user may change the team.
  def admin?(other_user)
    owner?(other_user) || team_members.role_admin.exists?(user: other_user)
  end

  # The support admins of the app (user role admin) can look at every team but not change it.
  def viewer?(other_user)
    other_user.role_admin? || member?(other_user)
  end

  def admin_viewer?(other_user)
    other_user.role_admin? || admin?(other_user)
  end

  private

  def initialize_url_identifier
    self.url_identifier ||= SecureRandom.alphanumeric(10).downcase
  end

  def create_owner_member!
    team_members.create!(role: :admin, user:, firstname: user.firstname, lastname: user.lastname, email: user.email)
  end
end
