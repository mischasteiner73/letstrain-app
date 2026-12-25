# frozen_string_literal: true

require 'test_helper'

class TeamPolicyTest < ActiveSupport::TestCase
  test 'members see the team, outsiders do not' do
    assert_predicate TeamPolicy.new(users(:boris), teams(:tennis_club)), :show?
    assert_not TeamPolicy.new(users(:dora), teams(:tennis_club)).show?
  end

  test 'only admins update the team' do
    assert_predicate TeamPolicy.new(users(:carla), teams(:tennis_club)), :update?
    assert_not TeamPolicy.new(users(:boris), teams(:tennis_club)).update?
  end

  test 'the scope holds only the teams of the user' do
    assert_equal [teams(:tennis_club)], TeamPolicy::Scope.new(users(:carla), Team).resolve.to_a
    assert_empty TeamPolicy::Scope.new(users(:dora), Team).resolve
  end
end
