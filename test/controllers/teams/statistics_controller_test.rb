# frozen_string_literal: true

require 'test_helper'

module Teams
  class StatisticsControllerTest < ActionDispatch::IntegrationTest
    test '#show, an admin sees how often members play together' do
      sign_in users(:anna)
      get team_season_statistic_path(teams(:tennis_club), seasons(:winter))

      assert_response :success
      assert_select '.qa-meeting-matrix .qa-meeting-cell', count: 2
      assert_select '.qa-summary-maximum', text: /1/
      assert_select '.qa-cost-row', 2
      assert_select '.qa-cost-total', text: 'CHF 0.00'
    end

    test '#show, a plain member is turned away' do
      sign_in users(:boris)
      get team_season_statistic_path(teams(:tennis_club), seasons(:winter))

      assert_redirected_to root_path
    end

    test '#show, is not found for outsiders' do
      sign_in users(:dora)
      get team_season_statistic_path(teams(:tennis_club), seasons(:winter))

      assert_response :not_found
    end
  end
end
