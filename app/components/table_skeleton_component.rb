# frozen_string_literal: true

class TableSkeletonComponent < ViewComponent::Base
  AUTO_COLUMN_DESKTOP_CLASS_MAPPING = {
    2 => 'sm:grid-cols-table-auto-2', 3 => 'sm:grid-cols-table-auto-3', 4 => 'sm:grid-cols-table-auto-4',
    5 => 'sm:grid-cols-table-auto-5', 6 => 'sm:grid-cols-table-auto-6'
  }.freeze

  FIXED_COLUMN_DESKTOP_CLASS_MAPPING = {
    2 => 'sm:grid-cols-table-fixed-2', 3 => 'sm:grid-cols-table-fixed-3', 4 => 'sm:grid-cols-table-fixed-4',
    5 => 'sm:grid-cols-table-fixed-5', 6 => 'sm:grid-cols-table-fixed-6'
  }.freeze

  DESKTOP_HEADER_COLUMN_SPAN_CLASS_MAPPING = {
    2 => 'sm:col-span-2', 3 => 'sm:col-span-3', 4 => 'sm:col-span-4', 5 => 'sm:col-span-5', 6 => 'sm:col-span-6'
  }.freeze

  renders_one :header_content
  renders_many :rows, RowComponent

  def initialize(desktop_columns:, additional_classes: nil, column_sizing: :auto)
    super()
    @additional_classes = additional_classes
    @column_sizing = column_sizing
    @desktop_columns = desktop_columns
  end

  def render?
    rows?
  end

  private

  attr_reader :additional_classes, :column_sizing, :desktop_columns

  def desktop_column_class
    mapping = column_sizing == :fixed ? FIXED_COLUMN_DESKTOP_CLASS_MAPPING : AUTO_COLUMN_DESKTOP_CLASS_MAPPING
    mapping.fetch(desktop_columns)
  end

  def mobile_column_class
    column_sizing == :fixed ? 'grid-cols-table-fixed-2' : 'grid-cols-table-auto-2'
  end

  def desktop_header_column_span_class
    DESKTOP_HEADER_COLUMN_SPAN_CLASS_MAPPING.fetch(desktop_columns)
  end
end
