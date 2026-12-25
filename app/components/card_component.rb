# frozen_string_literal: true

class CardComponent < ViewComponent::Base
  renders_many :sections

  def initialize(title: nil, additional_classes: nil)
    super()
    @title = title
    @additional_classes = additional_classes
  end

  private

  attr_reader :title, :additional_classes
end
