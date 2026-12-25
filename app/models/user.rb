# frozen_string_literal: true

class User < ApplicationRecord
  devise :database_authenticatable, :registerable,
         :recoverable, :rememberable, :trackable, :validatable, :timeoutable

  enum :role, {
    user: 'user',
    admin: 'admin'
  }, prefix: :role, default: :user

  validates :firstname, :lastname, presence: true
  validates :locale, inclusion: { in: ->(_) { I18n.available_locales.map(&:to_s) } }

  def timeout_in
    remember_created_at.present? ? Devise.remember_for : Devise.timeout_in
  end
end
