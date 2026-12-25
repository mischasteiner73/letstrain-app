# frozen_string_literal: true

require 'test_helper'

module Optimizations
  class ViolationRecorderTest < ActiveSupport::TestCase
    test '#record, stores every violation with its member, session and seat' do
      run = OptimizationRun.create!(season: seasons(:winter))
      anna = team_members(:anna_in_tennis_club).id
      session = training_sessions(:winter_first)
      seat = session.training_seats.first
      ViolationRecorder.new(run, [
                              { 'constraintName' => 'personUnavailable', 'level' => 'hard', 'score' => 1,
                                'personId' => anna, 'trainingSessionId' => session.id, 'trainingSeatId' => seat.id },
                              { 'constraintName' => 'playWithEverybody', 'level' => 'soft', 'score' => 13,
                                'details' => { 'partnerId' => '5', 'min' => '1', 'max' => '2', 'value' => '4' } }
                            ]).record

      assert_equal [['personUnavailable', anna, session.id, seat.id], ['playWithEverybody', nil, nil, nil]],
                   run.constraint_violations.order(:id).pluck(:constraint_name, :team_member_id,
                                                              :training_session_id, :training_seat_id)
      assert_equal [{}, { 'partnerId' => '5', 'min' => '1', 'max' => '2', 'value' => '4' }],
                   run.constraint_violations.order(:id).pluck(:details)
    end
  end
end
