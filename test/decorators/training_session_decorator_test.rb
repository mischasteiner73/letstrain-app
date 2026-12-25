# frozen_string_literal: true

require 'test_helper'

class TrainingSessionDecoratorTest < ActiveSupport::TestCase
  test '#display_starts_at and #display_ends_at, show the date and the time in Zurich time' do
    decorator = training_sessions(:winter_first).decorate

    assert_equal ['06.10.2026 18:00', '06.10.2026 19:30'], [decorator.display_starts_at, decorator.display_ends_at]
  end
end
