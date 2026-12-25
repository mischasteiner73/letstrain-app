# frozen_string_literal: true

class ChangeRequestDecorator < ApplicationDecorator
  def display_description
    key = swap? ? 'swap' : 'handover'
    I18n.t("change_requests.description.#{key}", requester: requester.decorate.full_name,
                                                 counterpart: counterpart.decorate.full_name,
                                                 give: starts_at_of(requester_seat), take: starts_at_of(requested_seat))
  end

  def badge_class
    case state
    when 'accepted' then 'lt-badge-green'
    when 'rejected' then 'lt-badge-red'
    when 'created' then 'lt-badge-clay'
    else 'lt-badge-gray'
    end
  end

  private

  def starts_at_of(seat)
    seat&.training_session&.decorate.then { |session| session&.display_starts_at }
  end
end
