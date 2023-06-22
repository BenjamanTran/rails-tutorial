class ApplyMailer < ApplicationMailer
  default from: "tantt@gmail.com"
  
  def job_application_success(apply)
    @apply = apply
    bcc_recipients=['admin@gmail.com','admin2@gmail.com']
    mail(to: @apply['user_email'],bcc: bcc_recipients ,subject: "Thank you for apply with VeNJOB")
  end
end
