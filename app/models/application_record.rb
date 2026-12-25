# frozen_string_literal: true

class ApplicationRecord < ActiveRecord::Base
  include Decoratable

  primary_abstract_class
end
