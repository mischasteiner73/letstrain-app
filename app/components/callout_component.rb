# frozen_string_literal: true

class CalloutComponent < ViewComponent::Base
  def initialize(text:, type:)
    super()
    @text = text
    @type = type
  end

  private

  attr_reader :text, :type

  def wrapper_classes
    case type
    when :alert then 'border border-lt-red bg-lt-red-05 text-lt-red qa-alert-box'
    when :notice then 'border border-lt-green bg-lt-green-05 text-lt-green-dark qa-notice-box'
    else ''
    end
  end
end
