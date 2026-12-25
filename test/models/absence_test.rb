# frozen_string_literal: true

require 'test_helper'

class AbsenceTest < ActiveSupport::TestCase
  setup do
    @member = team_members(:boris_in_tennis_club)
  end

  test 'requires start and end' do
    absence = @member.absences.new

    assert_not absence.valid?
    assert_equal %i[starts_on ends_on], absence.errors.attribute_names
  end

  test 'the end must not be before the start' do
    absence = @member.absences.new(starts_on: '2027-02-02', ends_on: '2027-02-01')

    assert_not absence.valid?
    assert_equal ['muss am oder nach dem Beginn liegen'], absence.errors[:ends_on]
  end

  test 'a single day and a range before any season exists are valid' do
    assert_predicate @member.absences.new(starts_on: '2030-02-01', ends_on: '2030-02-01'), :valid?
    assert_predicate @member.absences.new(starts_on: '2030-02-01', ends_on: '2030-02-14'), :valid?
  end

  test 'are deleted together with the member' do
    assert_difference 'Absence.count', -2 do
      @member.destroy!
    end
  end

  test '#locked? is true only for ranges touching a season whose absence deadline has passed' do
    assert_predicate absences(:boris_holiday), :locked?
    assert_not absences(:boris_summer).locked?
    assert_not @member.absences.new.locked?

    seasons(:winter).update!(absence_deadline: Date.current)

    assert_not absences(:boris_holiday).locked?
  end

  test 'dates in a locked period are invalid, also when an absence is moved out of it' do
    locked = @member.absences.new(starts_on: '2026-12-01', ends_on: '2026-12-05')

    assert_not locked.valid?
    assert locked.errors.added?(:starts_on, :locked)

    moved = absences(:boris_holiday)
    moved.assign_attributes(starts_on: '2028-01-01', ends_on: '2028-01-05')

    assert_not moved.valid?
  end

  test 'dates in a locked period are valid when the lock is skipped' do
    absence = @member.absences.new(starts_on: '2026-12-01', ends_on: '2026-12-05', skip_lock: true)

    assert_predicate absence, :valid?
  end

  test 'an absence outside of locked periods is valid' do
    assert_predicate @member.absences.new(starts_on: '2028-01-01', ends_on: '2028-01-05'), :valid?
  end
end
