# frozen_string_literal: true

class ChangeRequestExpirationJob < ApplicationJob
  def perform
    ChangeRequest.expirable.find_each(&:expire!)
  end
end
