# frozen_string_literal: true

class ApplicationController < ActionController::Base
  include Pundit::Authorization

  protect_from_forgery with: :exception

  around_action :switch_locale
  before_action :authenticate_user!
  before_action :configure_permitted_parameters, if: :devise_controller?

  rescue_from Pundit::NotAuthorizedError, with: :not_authorized

  protected

  def configure_permitted_parameters
    devise_parameter_sanitizer.permit(:sign_up, keys: %i[firstname lastname locale])
    devise_parameter_sanitizer.permit(:account_update, keys: %i[firstname lastname locale])
  end

  private

  def not_authorized
    redirect_to root_path, alert: t('errors.not_authorized')
  end

  def switch_locale(&)
    I18n.with_locale(requested_locale, &)
  end

  def requested_locale
    candidates = [current_user&.locale, session[:locale]]
    candidates.find { |locale| I18n.available_locales.map(&:to_s).include?(locale.to_s) } || I18n.default_locale
  end
end
