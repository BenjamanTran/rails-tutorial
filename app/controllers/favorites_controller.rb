class FavoritesController < ApplicationController
  before_action :authenticate_user!

  def index
    @jobs_favorite = Favorite.includes(job: :city).where(user_id: current_user.id).order(created_at: :desc).page(params[:page]).per(20)
    # @jobs_favorite = Kaminari.paginate_array(@jobs_favorite).page(params[:page]).per(20)
  end

  def create
    user_id = current_user.id
    params[:fv_job_id].nil? ? (job_id = session[:job_id]) : (job_id = params[:fv_job_id])
    
    apply_last = Apply.where("job_id= :job_id AND user_id = :user_id", { job_id: job_id, user_id: user_id }).last
    check_favorite = Favorite.find_by(job_id: job_id , user_id: user_id)
    check_history=History.find_by(job_id: job_id , user_id: user_id)
    if check_history.present?
      check_history.destroy
    end
    if apply_last.nil? && check_favorite.nil?
      favorite = Favorite.new(user_id: user_id, job_id: job_id)
      favorite.save
      session[:total_favorite] += 1
      redirect_to request.referrer
    end

  end

  def destroy
    
    if !params[:id].nil?
      favorite = Favorite.find(params[:id])
    else
      favorite = Favorite.find_by(job_id: params[:job_id], user_id: current_user.id)
    end
    favorite.destroy
    session[:total_favorite] -= 1
    redirect_to request.referrer
  end
end
