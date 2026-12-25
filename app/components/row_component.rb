# frozen_string_literal: true

class RowComponent < ViewComponent::Base
  ROW_SPAN_CLASS_MAPPING = {
    2 => 'sm:col-span-2', 3 => 'sm:col-span-3', 4 => 'sm:col-span-4', 5 => 'sm:col-span-5', 6 => 'sm:col-span-6'
  }.freeze

  ROW_SPAN_CONTENT_CLASS_MAPPING = {
    2 => 'sm:col-span-1', 3 => 'sm:col-span-2', 4 => 'sm:col-span-3', 5 => 'sm:col-span-4', 6 => 'sm:col-span-5'
  }.freeze

  renders_one :content_area
  renders_one :action_area

  def initialize(desktop_columns:, additional_classes: nil)
    super()
    @additional_classes = additional_classes
    @desktop_columns = desktop_columns
  end

  private

  attr_reader :additional_classes, :desktop_columns

  def row_span_class
    ROW_SPAN_CLASS_MAPPING.fetch(desktop_columns)
  end

  def row_content_span_class
    ROW_SPAN_CONTENT_CLASS_MAPPING.fetch(desktop_columns)
  end
end
