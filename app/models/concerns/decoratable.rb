# frozen_string_literal: true

module Decoratable
  extend ActiveSupport::Concern

  included do
    def self.decorator_klass
      "#{name}Decorator".constantize
    end
  end

  def decorate
    @decorate ||= decorator_klass.new(self)
  end

  delegate :decorator_klass, to: :class
end
