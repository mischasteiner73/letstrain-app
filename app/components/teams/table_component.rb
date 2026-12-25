# frozen_string_literal: true

module Teams
  class TableComponent < ViewComponent::Base
    def initialize(teams:)
      super()
      @teams = teams
    end

    private

    attr_reader :teams
  end
end
