class Admin::AdminsController < ApplicationController
  before_action :authenticate_admin, only: [:index]

  def index
    @cities = City.all
    @industries = Industry.all
  end

  def new
    @admin = Admin.new
  end

  def create
    
      
    
    admin = Admin.find_by(username: params[:admin][:username])

    if admin && admin.authenticate(params[:admin][:password])
      session[:admin_id] = admin.id
      redirect_to "/admin/applies"
    else
      flash.now[:notice] = "Email hoặc mật khẩu không đúng."
      render :new
    end
  end

  def destroy
    session.delete(:admin_id)
    redirect_to root_path
  end

  private

  def authenticate_admin
    if current_admin.nil?
      flash[:error] = "Bạn không có quyền truy cập trang này."
      redirect_to root_path
    end
  end

  def current_admin
    @current_admin = Admin.find(session[:admin_id]) if session[:admin_id]
  end
end
