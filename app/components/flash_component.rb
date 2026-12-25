# frozen_string_literal: true

class FlashComponent < ViewComponent::Base
  def initialize(notice: nil, alert: nil)
    super()
    @notice = notice
    @alert = alert
  end

  def render?
    notice.present? || alert.present?
  end

  private

  attr_reader :notice, :alert
end
