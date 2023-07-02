require 'csv'

class AdminsController < ApplicationController
  before_action :authenticate_admin, only: %i[index show]
  # around_action :skip_bullet

  # def skip_bullet
  #   Bullet.enable = false
  #   yield
  # ensure
  #   Bullet.enable = true
  # end
  def index
    @cities = City.all.order(name: :asc)
    @industries = Industry.all.order(name: :asc)
    if params['date_from(1i)'].present?
      input_time_from = DateTime.new(
        params['date_from(1i)'].to_i,
        params['date_from(2i)'].to_i,
        params['date_from(3i)'].to_i, 0, 0, 1
      ) - 7.hours
      input_time_to = DateTime.new(
        params['date_to(1i)'].to_i,
        params['date_to(2i)'].to_i,
        params['date_to(3i)'].to_i, 16, 59, 59
      )
      date_from = input_time_from.in_time_zone('Hanoi')
      date_to = input_time_to.in_time_zone('Hanoi')
    end
    @user_find = User.find_by(email: params[:email]) unless params[:email].nil?
    if @user_find.nil?
      u_apply = Apply.find_by(email: params[:email])
      @user_find = u_apply&.user
    end
    if !@user_find.nil? && date_from.present? && date_to.present?
      applied = @user_find.applies.where(created_at: date_from..date_to)
    elsif params[:email].blank? && date_from.present? && date_to.present?
      applied = Apply.where(created_at: date_from..date_to)
    elsif @user_find.nil?
      applied = []
    end
    # sunspot solr cannot search in list of jobs
    # list_id_apply=applied.pluck(:job_id).uniq
    # list_job_apply= Job.where('id in (?)',list_id_apply)
    if params[:industry_name].present? || params[:city_name].present?
      ids_job = applied.pluck(:job_id).uniq
      search = Job.search do
        if params[:city_name] != 'Khác' && params[:industry_name] != 'Khác'
          fulltext "\"#{params[:city_name]}\"" "\"#{params[:industry_name]}\""
        elsif params[:city_name] == 'Khác' && params[:industry_name] != 'Khác'
          fulltext "\"#{params[:city_name]}\"" do
            fields(:work_name, :company_province)
          end
          fulltext "\" #{params[:industry_name]}\"" if params[:industry_name].present?
        elsif params[:industry_name] == 'Khác' && params[:city_name] != 'Khác'
          fulltext "\"#{params[:industry_name]}\"" do
            fields(:industry_name)
          end
          fulltext "\"#{params[:city_name]}\"" if params[:city_name].present?
        elsif params[:industry_name] == 'Khác' && params[:city_name] == 'Khác'
          fulltext "\"#{params[:industry_name]}\"" do
            fields(:industry_name)
          end
          fulltext "\"#{params[:city_name]}\"" do
            fields(:work_name)
          end
        end
        with(:id, ids_job)
        paginate(page: 1, per_page: Job.count)
      end
      id_job_search = search.results.map(&:id)
      @matched_applied = applied.select { |apply| id_job_search.include?(apply.job_id) }
    else
      @matched_applied = applied
    end
    ids_apply = @matched_applied.map(&:id)
    @results = Apply.includes(:job).where(id: ids_apply)
    @results.each do |apply|
      utc_time = Time.strptime(apply.created_at.to_s, '%Y-%m-%d %H:%M:%S')
      apply.created_at = utc_time
    end
    session[:ids_applied] = @results.map(&:id)
    @results = Kaminari.paginate_array(@results).page(params[:page]).per(10)
  end

  def new
    @admin = Admin.new
  end

  def create
    admin = Admin.find_by(username: params[:admin][:username])
    if admin&.authenticate(params[:admin][:password])
      cookies[:admin_id] = {
        value: admin.id,
        expires: 1.week.from_now,
        httponly: true
      }
      redirect_to applies_path
    else
      flash.now[:notice] = 'Email hoặc mật khẩu không đúng.'
      render :new
    end
  end

  def destroy
    cookies.delete(:admin_id)
    redirect_to login_path
  end

  def show
    user_click = User.find(params[:user_id])
    @user = User.new(email: user_click.email, full_name: user_click.full_name, cv: user_click.cv)
  end

  def download
    results = Apply.includes(:job).where(id: session[:ids_applied])
    session.delete(:ids_applied)
    respond_to do |format|
      format.csv do
        csv_data = generate_csv_data(results)
        send_data csv_data, filename: "#{Time.now}.csv"
      end
    end
  end

  private

  def authenticate_admin
    return unless current_admin.nil?

    flash[:error] = 'Bạn không có quyền truy cập trang này.'
    redirect_to login_path
  end

  def current_admin
    @current_admin = Admin.find(cookies[:admin_id]) if cookies.key?(:admin_id)
  end

  def generate_csv_data(results)
    CSV.generate do |csv|
      csv << ['Apply ID', 'Job Title', 'Email', 'User Name', 'Created At', 'Job ID', 'User ID']
      results.each do |apply|
        csv << [apply.id, "\"#{apply.job.name}\"", apply.email, apply.full_name, apply.created_at, apply.job_id, apply.user_id]
      end
    end
  end
end
