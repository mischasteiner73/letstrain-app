# frozen_string_literal: true

require 'test_helper'

class AbsencePolicyTest < ActiveSupport::TestCase
  test 'every member of the team sees the absences' do
    assert_predicate AbsencePolicy.new(users(:carla), absences(:boris_summer)), :index?
    assert_not AbsencePolicy.new(users(:dora), absences(:boris_summer)).index?
  end

  test 'a member changes their own absences, another plain member cannot' do
    absence = absences(:boris_summer)

    assert_predicate AbsencePolicy.new(users(:boris), absence), :update?
    assert_predicate AbsencePolicy.new(users(:boris), absence), :destroy?
    assert_not AbsencePolicy.new(users(:boris), Absence.new(team_member: team_members(:carla_in_tennis_club))).new?
  end

  test 'a member cannot delete an absence in a locked season, an admin can' do
    absence = absences(:boris_holiday)

    assert_not AbsencePolicy.new(users(:boris), absence).destroy?
    assert_predicate AbsencePolicy.new(users(:carla), absence), :destroy?
  end
end
