class UsersController < ApplicationController
  # before_action :authenticate_user!
  def index
    @user = current_user
  end

  def edit
    # @user = current_user
  end

  def update
    params[:user][:password].blank? ? change_password = false : change_password = true
    # params[:user][:cv]=current_user.cv if params[:user][:cv].blank?
    if current_user.valid_password?(params[:user][:current_password])
      if current_user.update(user_params)
        if change_password == true
          mailer = Devise::Mailer.new
          mailer.password_change(current_user).deliver
        end
        sign_in(current_user, bypass: true)
        redirect_to my_page_path
      else
        render :edit
      end
    else
      flash.now[:danger] = "Your old password is not correct."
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

  # def check_size_file
  #   uploaded_file = params[:user][:cv]
  #   if uploaded_file.present?
  #     uploader = CvUploader.new
  #     begin uploader.store!(uploaded_file)
  #       return true
  #     rescue
  #       return false
  #     end
  #   else
  #     return true
  #   end
  # end
end
