class ApplicationController < ActionController::Base
  def finish_email
    render template: "devise/registrations/finish_email"
  end
end
