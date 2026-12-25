# frozen_string_literal: true

require 'test_helper'

class SeasonDecoratorTest < ActiveSupport::TestCase
  test '#display_range shows start and end' do
    assert_equal '01.10.2026 – 31.03.2027', seasons(:winter).decorate.display_range
  end
end
