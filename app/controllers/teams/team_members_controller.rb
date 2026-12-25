# frozen_string_literal: true

module Teams
  class TeamMembersController < ApplicationController
    before_action :set_team
    before_action :set_team_member, only: %i[show edit update destroy]

    def index
      authorize @team, :show?
      @team_members = @team.team_members.order(:firstname, :lastname)
    end

    def show; end

    def new
      @team_member = @team.team_members.new
      authorize @team_member
    end

    def edit; end

    def create
      @team_member = @team.team_members.new(team_member_params)
      authorize @team_member

      if @team_member.save
        redirect_to team_team_members_path(@team)
      else
        render :new, status: :unprocessable_content
      end
    end

    def update
      if @team_member.update(team_member_params)
        redirect_to team_team_member_path(@team, @team_member)
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @team_member.destroy!

      redirect_to team_team_members_path(@team)
    end

    private

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_team_member
      @team_member = @team.team_members.find(params.expect(:id))
      authorize @team_member
    end

    def team_member_params
      params.expect(team_member: %i[firstname lastname email play_mode play_percentage minimum_trainings
                                    maximum_trainings role])
    end
  end
end
