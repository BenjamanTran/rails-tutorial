class ApplicationController < ActionController::Base
  def finish_email
    render template: "devise/registrations/finish_email"
  end
  def after_sign_in_path_for(resource)
    '/my' 
  end
end
