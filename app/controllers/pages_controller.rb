# frozen_string_literal: true

# The public pages every visitor can read.
class PagesController < ApplicationController
  skip_before_action :authenticate_user!

  def imprint; end

  def privacy; end
end
