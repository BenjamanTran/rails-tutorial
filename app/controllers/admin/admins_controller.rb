class Admin::AdminsController < ApplicationController
  before_action :authenticate_admin, only: [:index]

  def index
    @cities = City.all
    @industries = Industry.all
    @user = User.find_by(email: params[:email]) if !params[:email].nil?
    if !@user.nil?
      @email_applied = @user.applies.where(date: params[:date_from]..params[:date_to]).order(created_at: :desc).map(&:job)
      time_applied = @user.applies.where(date: params[:date_from]..params[:date_to]).order(created_at: :desc).pluck(:created_at)
      @email_applied.each_with_index do |job, index|
        utc_time = Time.strptime(time_applied[index].to_s, "%Y-%m-%d %H:%M:%S")
        local_time = utc_time.in_time_zone("Asia/Ho_Chi_Minh")
        job.created_at = local_time
      end
      # @search =  @email_applied.search do
      #   fulltext "\"#{params[:city_name]}\""
      #   paginate :page => params[:page], :per_page => 20
      # end
       @email_applied = Kaminari.paginate_array(@email_applied).page(params[:page]).per(20)
    end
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
    redirect_to "/admin/login"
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
