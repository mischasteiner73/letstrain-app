# frozen_string_literal: true

class IconActionComponent < ViewComponent::Base
  THEME_CLASSES = {
    'green' => 'text-lt-green hover:bg-lt-green-05',
    'red' => 'text-lt-red hover:bg-lt-red-05'
  }.freeze

  def initialize(action_text:, icon:, theme: 'green')
    super()
    @action_text = action_text
    @icon = icon
    @theme = theme
  end

  private

  attr_reader :action_text, :icon, :theme

  def theme_classes
    THEME_CLASSES.fetch(theme)
  end
end
