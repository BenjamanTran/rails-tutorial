class ApplyMailer < ApplicationMailer
  default from: "tantt@gmail.com"

  def job_application_success(apply)
    @apply = apply
    mail(to: @apply['user_email'], subject: "Thank you for apply with VeNJOB")
  end
end
