class ApplicationController < ActionController::Base
  def finish_email
    render template: 'devise/registrations/finish_email'
  end

  def after_sign_in_path_for(_resource)
    '/my'
  end

  def not_found
    respond_to do |format|
      format.html { render file: "#{Rails.root}/public/404.html", status: :not_found }
      format.any { head :not_found }
    end
  end
end
