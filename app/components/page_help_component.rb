# frozen_string_literal: true

# Modal with the help text of a page, opened with the help icon of the ContentComponent.
class PageHelpComponent < ViewComponent::Base
  def initialize(title:)
    super()
    @title = title
  end

  private

  attr_reader :title
end
