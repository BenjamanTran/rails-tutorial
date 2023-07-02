# frozen_string_literal: true

module Users
  class RegistrationsController < Devise::RegistrationsController
    # GET /resource/sign_up

    # POST /resource
    def create
      user_param = params.require(:user).permit(:email)
      @user = User.new(user_param)
      @user.password = generate_random_password
      @user.full_name = 'update_later'
      if @user.save
        flash[:notice] = 'successfully created account'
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
        sign_in(resource, bypass: true)
        redirect_to my_page_path
      else
        render :edit
      end
    end

    private

    def generate_random_password
      charset = Array('A'..'Z') + Array('a'..'z') + Array('0'..'9')
      Array.new(8) { charset.sample }.join
    end

    def user_params
      params.require(:user).permit(:email, :password, :password_confirmation, :full_name, :cv)
    end
  end
end
