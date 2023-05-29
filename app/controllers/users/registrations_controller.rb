# frozen_string_literal: true

class Users::RegistrationsController < Devise::RegistrationsController
  # before_action :configure_sign_up_params, only: [:create]
  # before_action :configure_account_update_params, only: [:update]

  # GET /resource/sign_up
  def new
    super
  end

  # POST /resource
  def create
    user_param = params.require(:user).permit(:email)
    @user = User.new(user_param)
    @user.password = generate_random_password
    if @user.save
      flash[:notice] = "successfully created product"
      # @user.send_confirmation_instructions
      redirect_to register_step_two_path
    else
      render :new
    end
  end

  # GET /resource/edit
  def edit
    @user = User.find_by(confirmation_token: params[:code])
  end

  # PUT /resource
  def update
    if resource.update(user_params)
      redirect_to jobs_url
    else
      render :edit
    end
  end

  private

  def generate_random_password
    charset = Array("A".."Z") + Array("a".."z") + Array("0".."9")
    Array.new(8) { charset.sample }.join
  end

  def user_params
    params.require(:user).permit(:email, :password, :password_confirmation, :full_name, :cv)
  end
end
