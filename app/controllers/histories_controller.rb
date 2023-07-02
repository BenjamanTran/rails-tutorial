class HistoriesController < ApplicationController
  before_action :authenticate_user!

  def index
    viewed_jobs = History.includes(job: :city).where(user_id: current_user.id).order(created_at: :desc)
    @history_jobs = viewed_jobs.limit(20)
    return unless viewed_jobs.count > 20

    oldest_viewed_jobs = viewed_jobs.offset(20)
    oldest_viewed_jobs.destroy_all
  end
end
