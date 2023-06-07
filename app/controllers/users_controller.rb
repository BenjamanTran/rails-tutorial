class UsersController < ApplicationController
  # before_action :authenticate_user!
  def index
    @user = current_user
  end

  def edit
    @user = current_user
  end

  def update
    if current_user.valid_password?(params[:user][:current_password])
      if current_user.update(user_params)
        sign_in(current_user, bypass: true)
        redirect_to my_page_path
      else
        flash.now[:notice] = "your new password shoter than 8 characters"
        render :edit
      end
    else
      flash.now[:notice] = "your current password not correct"
      render :edit
    end
  end

  private

  def user_params
    if params[:user][:password].blank?
      params[:user][:password] = params[:user][:current_password]
    end
    params.require(:user).permit(:full_name, :cv, :password)
  end
end
