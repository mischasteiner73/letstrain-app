# frozen_string_literal: true

class TeamMemberDecorator < ApplicationDecorator
  def status
    if owner?
      :owner
    elsif user_id.present?
      :joined
    else
      :not_joined
    end
  end

  def display_play
    if play_mode_range?
      return I18n.t('teams.team_members.play.range', minimum: minimum_trainings,
                                                     maximum: maximum_trainings)
    end

    "#{play_percentage} %"
  end

  def full_name
    "#{firstname} #{lastname}"
  end

  def short_name
    "#{firstname} #{lastname.to_s.first}."
  end
end
