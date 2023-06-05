class AppliesController < ApplicationController
  before_action :authenticate_user!
  def index
    @applied_job=Apply.where(user_id: current_user.id).order(created_at: :desc).map(&:job)
    time_applied=Apply.where(user_id: current_user.id).order(created_at: :desc).pluck(:created_at)
    @applied_job.each_with_index do |job, index|
      utc_time = Time.strptime(time_applied[index].to_s, "%Y-%m-%d %H:%M:%S")
      local_time = utc_time.in_time_zone("Asia/Ho_Chi_Minh")
      job.created_at = local_time
    end
    @applied_job = Kaminari.paginate_array(@applied_job).page(params[:page]).per(20)

  end
  def new_apply
    @apply = Apply.new
    if !params[:job_id].nil?
      session[:job_id]=params[:job_id]
    end
  end

  def create_apply
    apply = Apply.new(apply_params)
    apply.job_id = session[:job_id]
    apply.user_id = current_user.id
    session[:apply] = apply
    redirect_to show_confirm_apply_path
  end

  def show_confirm
    @apply = Apply.new
  end

  def submit_apply
    apply = Apply.new(submit_params)
    apply_info = session[:apply]
    apply_info["user_email"] = apply.user.email
    apply_info["user_name"] = apply.user.full_name
    apply_info["title"] = apply.job.name
    apply_info["location"] = apply.job.city.name
    apply_info["company"] = apply.job.company_name
    apply_info["cv"] = 'http://127.0.0.1:3000'+apply.user.cv.url.to_s

    ApplyMailer.job_application_success(apply_info).deliver_now
    apply.save!
    favorited =Favorite.where("job_id= :job_id AND user_id = :user_id", { job_id: apply.job_id, user_id: apply.user_id }).last
    historied =History.where("job_id= :job_id AND user_id = :user_id", { job_id: apply.job_id, user_id: apply.user_id }).last
    if !favorited.nil?
      favorited.destroy
      session[:total_favorite] -= 1
    end
    if !historied.nil?
      historied.destroy
    end
    session.delete(:apply)
    session.delete(:job_id)
    redirect_to done_apply_path
  end

  def done_apply
  end

  private

  def apply_params
    params.require(:apply).permit(:email, :full_name, :cv,:job_id)
  end

  def submit_params
    params.require(:apply).permit(:email, :full_name, :cv, :job_id, :user_id)
  end
end
