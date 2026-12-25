# frozen_string_literal: true

require 'test_helper'

module Optimizations
  class ResultApplierTest < ActiveSupport::TestCase
    setup do
      @season = seasons(:winter)
      @session = training_sessions(:winter_second)
      @carla = team_members(:carla_in_tennis_club)
    end

    test '#apply, fills the open seats and keeps the pinned ones' do
      free_seats = @session.training_seats.free.order(:id).first(2)
      pinned = training_sessions(:winter_first).training_seats.assigned.first
      schedule = { 'trainingSeats' => [
        { 'id' => free_seats.first.id, 'personId' => @carla.id },
        { 'id' => free_seats.last.id, 'personId' => nil },
        { 'id' => pinned.id, 'personId' => team_members(:erik_invited).id }
      ] }

      ResultApplier.new(@season, schedule).apply

      assert_equal @carla.id, free_seats.first.reload.team_member_id
      assert_not free_seats.first.pinned
      assert_nil free_seats.last.reload.team_member_id
      assert_not_equal team_members(:erik_invited).id, pinned.reload.team_member_id
    end

    test '#apply, replaces the seats of an earlier run' do
      earlier = @session.training_seats.order(:id).first
      earlier.update!(team_member: @carla)
      later = @session.training_seats.order(:id).second
      schedule = { 'trainingSeats' => [{ 'id' => later.id, 'personId' => @carla.id }] }

      ResultApplier.new(@season, schedule).apply

      assert_nil earlier.reload.team_member_id
      assert_equal @carla.id, later.reload.team_member_id
    end
  end
end
