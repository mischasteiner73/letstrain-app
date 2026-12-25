# frozen_string_literal: true

module NavigationHelper
  def navigation_tree
    Navigation::TreeBuilder.new(team: current_team, team_member: current_team_member, season: current_season,
                                controller_path:, current_user:).main_navigation_tree
  end
end
