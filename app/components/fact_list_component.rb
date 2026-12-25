# frozen_string_literal: true

class FactListComponent < ViewComponent::Base
  renders_many :facts, FactRowComponent
end
