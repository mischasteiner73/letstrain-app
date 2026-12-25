# frozen_string_literal: true

module V1
  class BaseController < ApplicationController
    private

    def not_authorized
      head :forbidden
    end

    def visible_team_ids
      policy_scope(Team).select(:id)
    end
  end
end
