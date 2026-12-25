# frozen_string_literal: true

class ApplicationDecorator < SimpleDelegator
  include AbstractController::Translation
end
