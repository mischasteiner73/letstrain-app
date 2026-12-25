# frozen_string_literal: true

module Users
  class RegistrationsController < Devise::RegistrationsController
    def create
      super do |user|
        accept_invitation(user) if user.persisted?
      end
    end

    protected

    def after_sign_up_path_for(resource)
      return team_path(@invited_team) if @invited_team

      super
    end

    # The current password is only required when the email or the password changes.
    def update_resource(resource, params)
      return super if credentials_change?(resource, params)

      resource.update_without_password(params.except(:current_password))
    end

    private

    def accept_invitation(user)
      team_member = TeamMember.find_by(token: params[:invitation_token], user: nil)
      return if team_member.nil?

      team_member.accept_invitation!(user)
      @invited_team = team_member.team
    end

    def credentials_change?(resource, params)
      params[:password].present? || params[:password_confirmation].present? ||
        (params[:email].present? && params[:email].downcase.strip != resource.email)
    end
  end
end
