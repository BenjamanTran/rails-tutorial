class ApplyMailer < ApplicationMailer
  default from: 't16021999@gmail.com'

  def job_application_success(apply)
    @apply = apply
    bcc_recipients = ['tanttfx00876@funix.edu.vn']
    mail(to: @apply['user_email'], bcc: bcc_recipients, subject: 'Thank you for apply with VeNJOB')
  end
end
