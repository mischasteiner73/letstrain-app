# frozen_string_literal: true

class ContentComponent < ViewComponent::Base
  renders_one :actions_section, 'Content::ActionMenuComponent'

  def initialize(title:, page_icon: nil, layout: :medium)
    super()
    @title = title
    @page_icon = page_icon
    @layout = layout
  end

  private

  attr_reader :title, :page_icon, :layout

  def wrapper_class
    case layout
    when :medium then 'sm:w-full lt-content-width'
    when :small then 'sm:w-full lt-small-content-width'
    when :wide then 'lt-min-content-width sm:w-fit sm:mx-auto'
    else 'sm:w-full'
    end
  end
end
