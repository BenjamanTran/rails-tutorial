# frozen_string_literal: true

class Users::PasswordsController < Devise::PasswordsController
  # GET /resource/password/new
  # def new
  #   super
  # end

  # POST /resource/password
  # def create
  #   super
  # end

  # GET /resource/password/edit?reset_password_token=abcdef
  def edit
    email = User.with_reset_password_token(params[:token])&.email
    if email.nil?
      redirect_to new_user_session_path
    else
      session[:email] = email
      self.resource = resource_class.new
      set_minimum_password_length
      resource.reset_password_token = params[:token]
    end

    # super
  end

  # PUT /resource/password
  def update
    super
    mailer = Devise::Mailer.new
    mailer.password_change(resource).deliver
    session.delete(:email)
  end

  protected

  def after_resetting_password_path_for(resource)
    super(resource)
  end

  # The path used after sending reset password instructions
  def after_sending_reset_password_instructions_path_for(resource_name)
    super(resource_name)
  end

  def assert_reset_token_passed
    if params[:token].blank?
      set_flash_message(:alert, :no_token)
      redirect_to new_session_path(resource_name)
    end
  end
end
