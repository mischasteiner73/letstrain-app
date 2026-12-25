# frozen_string_literal: true

module Teams
  class AbsencesController < ApplicationController
    before_action :set_team
    before_action :set_team_member
    before_action :set_absence, only: %i[edit update destroy]

    def index
      authorize @team_member, :show?
      @absences = @team_member.absences.chronological
    end

    def new
      @absence = @team_member.absences.new
      authorize @absence
    end

    def edit; end

    def create
      @absence = @team_member.absences.new(absence_params)
      @absence.skip_lock = @team.admin?(current_user)
      authorize @absence

      if @absence.save
        redirect_to team_team_member_absences_path(@team, @team_member)
      else
        render :new, status: :unprocessable_content
      end
    end

    def update
      @absence.skip_lock = @team.admin?(current_user)
      @absence.assign_attributes(absence_params)
      authorize @absence, :update?

      if @absence.save
        redirect_to team_team_member_absences_path(@team, @team_member)
      else
        render :edit, status: :unprocessable_content
      end
    end

    def destroy
      @absence.destroy!

      redirect_to team_team_member_absences_path(@team, @team_member)
    end

    private

    def set_team
      @team = policy_scope(Team).find_by!(url_identifier: params.expect(:team_url_identifier))
    end

    def set_team_member
      @team_member = @team.team_members.find(params.expect(:team_member_id))
    end

    def set_absence
      @absence = @team_member.absences.find(params.expect(:id))
      authorize @absence
    end

    def absence_params
      params.expect(absence: %i[starts_on ends_on])
    end
  end
end
