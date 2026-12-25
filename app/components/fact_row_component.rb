# frozen_string_literal: true

class FactRowComponent < ViewComponent::Base
  def initialize(label:, value:, value_alignment: :left, additional_classes: nil)
    super()
    @label = label
    @value = value
    @value_alignment = value_alignment
    @additional_classes = additional_classes
  end

  private

  attr_reader :label, :value, :value_alignment, :additional_classes

  def value_alignment_class
    value_alignment == :left ? 'text-left' : 'sm:text-right'
  end
end
