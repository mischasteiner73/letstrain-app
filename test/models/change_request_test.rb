# frozen_string_literal: true

require 'test_helper'

class ChangeRequestTest < ActiveSupport::TestCase
  include ActionMailer::TestHelper

  setup do
    travel_to Time.zone.local(2026, 10, 1, 12)
    seasons(:winter).state_released!
    @boris = team_members(:boris_in_tennis_club)
    @carla = team_members(:carla_in_tennis_club)
    @boris_seat = training_seats(:winter_first_boris)
    @carla_seat = training_seats(:winter_second_free_a)
    @carla_seat.update!(team_member: @carla)
  end

  test 'accepting a swap exchanges the two seats and pins them' do
    request = ChangeRequest.create!(requester_seat: @boris_seat, requested_seat: @carla_seat)

    assert_equal [@boris, @carla], [request.requester, request.counterpart]

    request.accept!

    assert_predicate request.reload, :state_accepted?
    assert_equal [@carla, @boris], [@boris_seat.reload.team_member, @carla_seat.reload.team_member]
    assert_predicate @boris_seat, :pinned?
  end

  test 'accepting a handover gives the seat to the receiver' do
    request = ChangeRequest.create!(requester_seat: @boris_seat, counterpart: @carla)

    request.accept!

    assert_equal @carla, @boris_seat.reload.team_member
    assert_predicate request.reload, :handover?
  end

  test 'rejecting or withdrawing leaves the seats alone' do
    rejected = ChangeRequest.create!(requester_seat: @boris_seat, counterpart: @carla)
    rejected.reject!
    withdrawn = ChangeRequest.create!(requester_seat: @boris_seat, counterpart: @carla)
    withdrawn.withdraw!

    assert_predicate rejected.reload, :state_rejected?
    assert_not ChangeRequest.exists?(withdrawn.id)
    assert_equal @boris, @boris_seat.reload.team_member
  end

  test 'a second open request for the same seat is refused' do
    ChangeRequest.create!(requester_seat: @boris_seat, counterpart: @carla)
    second = ChangeRequest.new(requester_seat: @boris_seat, counterpart: team_members(:anna_in_tennis_club))

    assert_not second.valid?
    assert_includes second.errors.details[:base], { error: :already_requested }
  end

  test 'a locked season refuses requests' do
    seasons(:winter).state_locked!
    request = ChangeRequest.new(requester_seat: @boris_seat.reload, counterpart: @carla)

    assert_not request.valid?
    assert_includes request.errors.details[:base], { error: :not_released }
  end

  test 'a member that already plays in the training can not receive it, an absent one can' do
    anna = team_members(:anna_in_tennis_club)
    playing = ChangeRequest.new(requester_seat: @boris_seat, counterpart: anna)
    @carla.absences.create!(starts_on: '2026-10-06', ends_on: '2026-10-06', skip_lock: true)

    assert_not playing.valid?
    assert_includes playing.errors.details[:base], { error: :already_in_training }
    assert_predicate ChangeRequest.new(requester_seat: @boris_seat, counterpart: @carla), :valid?
  end

  test 'a seat given to somebody else makes the open request obsolete' do
    request = ChangeRequest.create!(requester_seat: @boris_seat, counterpart: @carla)

    @boris_seat.assign_manually(team_members(:erik_invited).id)

    assert_predicate request.reload, :state_obsolete?
  end

  test 'accepting a request that clashes in the meantime makes it obsolete and keeps the seats' do
    request = ChangeRequest.create!(requester_seat: @boris_seat, counterpart: @carla)
    training_seats(:winter_first_free_a).update!(team_member: @carla)

    request.accept!

    assert_predicate request.reload, :state_obsolete?
    assert_equal @boris, @boris_seat.reload.team_member
  end

  test '.expirable finds the open requests of trainings that have started' do
    request = ChangeRequest.create!(requester_seat: @boris_seat, counterpart: @carla)

    assert_empty ChangeRequest.expirable
    travel_to Time.zone.local(2026, 10, 7, 12)

    assert_equal [request], ChangeRequest.expirable.to_a
  end

  test 'sends a mail to the counterpart when created and to the requester when answered' do
    request = nil

    assert_enqueued_emails(1) { request = ChangeRequest.create!(requester_seat: @boris_seat, counterpart: @carla) }
    assert_enqueued_emails(1) { request.reject! }
  end
end
