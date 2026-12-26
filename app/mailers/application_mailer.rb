# frozen_string_literal: true

class ApplicationMailer < ActionMailer::Base
  default from: 'info@pia-planer.ch'
  layout 'mailer'
end
