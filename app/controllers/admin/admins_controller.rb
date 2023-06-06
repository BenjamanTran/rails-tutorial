class Admin::AdminsController < ApplicationController
  before_action :authenticate_admin

  def new
    @admin=Admin.new
  end
  def create
    admin = Admin.find_by(username: params[:admin][:username])
  
    if admin && admin.authenticate(params[:admin][:password])
      session[:admin_id] = admin.id
      redirect_to jobs_url
    else
      flash.now[:notice] = "Email hoặc mật khẩu không đúng."
      render :new
    end
  end

  private

  def authenticate_admin
    unless current_admin || current_user.nil?
      flash[:error] = "Bạn không có quyền truy cập trang này."
      redirect_to root_path
    end
  end

  def current_admin
    @current_admin ||= Admin.find(session[:admin_id]) if session[:admin_id]
  end
end
