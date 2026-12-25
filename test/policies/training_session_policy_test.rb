# frozen_string_literal: true

require 'test_helper'

class TrainingSessionPolicyTest < ActiveSupport::TestCase
  test 'the scope hides the trainings of a locked season from plain members' do
    assert_empty TrainingSessionPolicy::Scope.new(users(:boris), TrainingSession).resolve

    seasons(:winter).state_released!

    assert_includes TrainingSessionPolicy::Scope.new(users(:boris), TrainingSession).resolve,
                    training_sessions(:winter_first)
  end

  test 'the scope shows admins the trainings of a locked season in their team only' do
    assert_includes TrainingSessionPolicy::Scope.new(users(:carla), TrainingSession).resolve,
                    training_sessions(:winter_first)
    assert_empty TrainingSessionPolicy::Scope.new(users(:dora), TrainingSession).resolve
  end
end
