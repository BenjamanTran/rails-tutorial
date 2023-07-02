class FavoritesController < ApplicationController
  before_action :authenticate_user!, only: %i[index set_favorite destroy]

  def index
    @jobs_favorite = Favorite.includes(job: :city).where(user_id: current_user.id).order(created_at: :desc).page(params[:page]).per(20)
    # @jobs_favorite = Kaminari.paginate_array(@jobs_favorite).page(params[:page]).per(20)
  end

  def set_favorite
    user_id = current_user.id
    params[:fv_job_id].nil? ? (job_id = session[:job_id]) : (job_id = params[:fv_job_id])
    @job = Job.find(job_id)
    apply_last = Apply.where('job_id= :job_id AND user_id = :user_id', { job_id: job_id, user_id: user_id }).last
    check_history = History.find_by(job_id: job_id, user_id: user_id)
    check_history.destroy if check_history.present?
    return unless apply_last.nil?

    @favorite = Favorite.new(job_id: job_id, user_id: user_id)
    respond_to do |format|
      @favorite.save
      @favorites = Favorite.where(user_id: current_user.id, job_id: job_id)
      format.js { render 'favorites/set_favorite' }
    end
  end

  def destroy
    @favorite = if params[:id].nil?
                  Favorite.find_by(job_id: params[:job_id], user_id: current_user.id)
                else
                  Favorite.find_by(job_id: params[:id], user_id: current_user.id)
                end
    @job = @favorite.job
    respond_to do |format|
      @favorite.destroy
      @favorites = Favorite.where(user_id: current_user.id, job_id: @favorite.id)
      if params[:id].present?
        format.js { render 'favorites/unfavorite' }
      else
        format.js { render 'favorites/set_favorite' }
      end
    end
  end
end
