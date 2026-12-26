# frozen_string_literal: true

module Navigation
  # Builds the three level navigation: top bar, sub bar and tabs above the content.
  class TreeBuilder
    include Rails.application.routes.url_helpers

    def initialize(team:, controller_path:, team_member: nil, season: nil, current_user: nil)
      @team = team
      @team_member = team_member
      @season = season
      @current_user = current_user
      @controller_path = controller_path
    end

    def main_navigation_tree
      @main_navigation_tree ||= build
    end

    private

    attr_reader :team, :team_member, :season, :controller_path, :current_user

    def build
      root = Item.new(label: 'root')
      return root if team.blank?

      [team_node, team_members_node, planning_node].each { |node| root << node }
      root
    end

    def team_node
      Item.new(label: I18n.t('navigation.team'), path: team_path(team), active: controller_path == 'teams')
    end

    def team_members_node
      section_node(
        label: I18n.t('navigation.team_members'), controller: 'teams/team_members',
        list_path: team_team_members_path(team), record: team_member, record_label: team_member&.decorate&.full_name,
        record_path: team_member && team_team_member_path(team, team_member), tabs: team_member_tabs,
        list_label: I18n.t('navigation.overview'), tab_label: I18n.t('navigation.all')
      )
    end

    # Planning holds the seasons, the rules of the optimizer and the selected season.
    def planning_node
      node = Item.new(label: I18n.t('navigation.planning'), active: controller_path == 'teams/seasons')
      node << seasons_node
      node << rules_node
      node << season_node if season
      node
    end

    def seasons_node
      list_node(I18n.t('navigation.seasons'), team_seasons_path(team), 'teams/seasons', season)
    end

    def season_node
      detail_node(season.name, team_season_path(team, season), 'teams/seasons', season_tabs)
    end

    def rules_node
      list_node(I18n.t('navigation.optimization'), team_team_optimization_rules_path(team),
                'teams/team_optimization_rules', nil, tab_label: I18n.t('navigation.rules'),
                                                      access: -> { rules_policy.index? })
    end

    def rules_policy
      Pundit.policy(current_user, TeamOptimizationRule.new(team:))
    end

    def team_member_tabs
      return [] unless team_member

      [absences_tab, upcoming_trainings_tab, change_requests_tab]
    end

    def absences_tab
      Item.new(label: I18n.t('navigation.absences'), path: team_team_member_absences_path(team, team_member),
               active: controller_path == 'teams/absences')
    end

    def upcoming_trainings_tab
      Item.new(label: I18n.t('navigation.upcoming_trainings'),
               path: team_team_member_upcoming_trainings_path(team, team_member),
               active: controller_path == 'teams/upcoming_trainings')
    end

    def change_requests_tab
      Item.new(label: I18n.t('navigation.change_requests'),
               path: team_team_member_change_requests_path(team, team_member),
               active: controller_path == 'teams/change_requests',
               access: -> { Pundit.policy(current_user, team_member).show_change_requests? })
    end

    def season_tabs
      [training_sessions_tab, plan_tab, statistics_tab]
    end

    def training_sessions_tab
      Item.new(label: I18n.t('navigation.training_sessions'), path: team_season_training_sessions_path(team, season),
               active: controller_path == 'teams/training_sessions',
               access: -> { Pundit.policy(current_user, season.training_sessions.new).index? })
    end

    def plan_tab
      Item.new(label: I18n.t('navigation.season_plan'), path: team_season_plan_path(team, season),
               active: controller_path == 'teams/plans', access: -> { Pundit.policy(current_user, season).show_plan? })
    end

    def statistics_tab
      Item.new(label: I18n.t('navigation.statistics'), path: team_season_statistic_path(team, season),
               active: controller_path == 'teams/statistics', access: -> { statistics_allowed? })
    end

    def statistics_allowed?
      Pundit.policy(current_user, season).show_statistics?
    end

    def section_node(label:, controller:, list_path:, record:, record_label:, record_path:, # rubocop:disable Metrics/ParameterLists
                     list_label: label, tab_label: list_label, tabs: [])
      node = Item.new(label:, active: controller_path == controller)
      node << list_node(list_label, list_path, controller, record, tab_label:)
      node << detail_node(record_label, record_path, controller, tabs) if record
      node
    end

    # second level entry of a list with its single third level tab, active as long as no record is selected
    def list_node(label, path, list_controller_path, selected, tab_label: label, access: nil) # rubocop:disable Metrics/ParameterLists
      active = controller_path == list_controller_path && selected.nil?
      Item.new(label:, path:, active:, access:) << Item.new(label: tab_label, path:, active:)
    end

    def detail_node(label, path, controller, tabs)
      detail_active = controller_path == controller && tabs.none?(&:active?)
      node = Item.new(label:, path:)
      node << Item.new(label: I18n.t('navigation.detail'), path:, active: detail_active)
      tabs.each { |tab| node << tab }
      node
    end
  end
end
