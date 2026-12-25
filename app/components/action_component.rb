# frozen_string_literal: true

class ActionComponent < ViewComponent::Base
  def initialize(action_class:, icon: nil, title: nil, variant: nil)
    super()
    @title = title
    @icon = icon
    @action_class = action_class
    @variant = variant || :large
  end

  private

  attr_reader :title, :icon, :action_class, :variant

  def size_classes
    variant == :small ? 'min-w-[32px] min-h-[32px] text-base' : 'min-w-[36px] min-h-[36px] text-lg'
  end
end
