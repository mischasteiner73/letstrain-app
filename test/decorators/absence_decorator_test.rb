# frozen_string_literal: true

require 'test_helper'

class AbsenceDecoratorTest < ActiveSupport::TestCase
  test '#display_range shows a single day or a range' do
    absence = absences(:boris_holiday)

    assert_equal '20.12.2026 – 03.01.2027', absence.decorate.display_range

    absence.ends_on = absence.starts_on

    assert_equal '20.12.2026', absence.decorate.display_range
  end
end
