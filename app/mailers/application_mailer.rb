class ApplicationMailer < ActionMailer::Base
  default from: "#{ENV.fetch('MAIL_USER', nil)}"
  layout "mailer"
end
