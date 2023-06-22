# frozen_string_literal: true

class Users::SessionsController < Devise::SessionsController
  # before_action :configure_sign_in_params, only: [:create]

  # GET /resource/sign_in
  def new
    super
  end

  # POST /resource/sign_in
  def create
    super
    viewed_jobs = History.where(user_id: current_user.id).order(created_at: :desc)
    if viewed_jobs.count > 20
      oldest_viewed_jobs = viewed_jobs.offset(20)
      oldest_viewed_jobs.destroy_all
    end
  end

  # DELETE /resource/sign_out
  def destroy
    super
    session.delete(:total_favorite)
  end

  # protected

  # If you have extra params to permit, append them to the sanitizer.
  # def configure_sign_in_params
  #   devise_parameter_sanitizer.permit(:sign_in, keys: [:attribute])
  # end
end
