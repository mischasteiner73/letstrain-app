# frozen_string_literal: true

class FieldHelpComponent < ViewComponent::Base
  def initialize(template_id:)
    super()
    @template_id = template_id
  end

  private

  attr_reader :template_id
end
