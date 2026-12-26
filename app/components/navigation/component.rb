# frozen_string_literal: true

module Navigation
  class Component < ViewComponent::Base
    def initialize(controller_path:, team: nil, team_member: nil, season: nil, current_user: nil, # rubocop:disable Metrics/ParameterLists
                   notice: nil, alert: nil)
      super()
      @current_user = current_user
      @tree = TreeBuilder.new(team: persisted(team), team_member: persisted(team_member), season: persisted(season),
                              controller_path:, current_user:).main_navigation_tree
      @notice = notice
      @alert = alert
    end

    private

    # forms of new records pass unsaved ones
    def persisted(record)
      record if record&.persisted?
    end

    attr_reader :tree, :current_user, :notice, :alert

    def top_level_items
      tree.accessible_children
    end

    def second_level_items
      @second_level_items ||= tree.active_child&.accessible_children || []
    end

    def third_level_items
      @third_level_items ||= tree.active_child&.active_child&.accessible_children || []
    end

    def first_level_class(item)
      item.active? ? 'lt-first-level-navigation-active' : 'lt-first-level-navigation-inactive'
    end

    def second_level_class(item)
      item.active? ? 'lt-second-level-navigation-active' : 'lt-second-level-navigation-inactive'
    end

    def third_level_class(item)
      class_names('lt-third-level-navigation-base', 'lt-third-level-navigation-active qa-active': item.active?)
    end
  end
end
