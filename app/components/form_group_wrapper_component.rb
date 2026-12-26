# frozen_string_literal: true

class FormGroupWrapperComponent < ViewComponent::Base
  def initialize(title: nil, help_template_id: nil, additional_classes: nil)
    super()
    raise ArgumentError, 'Title must be given if providing a help text!' if help_template_id.present? && title.blank?

    @title = title
    @help_template_id = help_template_id
    @additional_classes = additional_classes
  end

  private

  attr_reader :title, :help_template_id, :additional_classes
end
