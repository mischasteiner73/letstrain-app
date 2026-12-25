# frozen_string_literal: true

class LocalesController < ApplicationController
  skip_before_action :authenticate_user!

  def update
    locale = params[:locale].to_s
    return head :unprocessable_content unless I18n.available_locales.map(&:to_s).include?(locale)

    session[:locale] = locale
    current_user&.update!(locale:)
    redirect_back_or_to root_path
  end
end
