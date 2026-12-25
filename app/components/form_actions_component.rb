# frozen_string_literal: true

class FormActionsComponent < ViewComponent::Base
  def initialize(back_path: nil, save_title: nil)
    super()
    @back_path = back_path
    @save_title = save_title
  end

  private

  attr_reader :back_path

  def save_title
    @save_title || t('actions.save')
  end
end
