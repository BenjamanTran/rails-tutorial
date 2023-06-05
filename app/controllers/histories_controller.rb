class HistoriesController < ApplicationController
  before_action :authenticate_user!

  def index
    viewed_jobs = History.where(user_id: current_user.id).order(created_at: :desc)
    @history_jobs=viewed_jobs.limit(20).map(&:job)
    if viewed_jobs.count > 20
      oldest_viewed_jobs = viewed_jobs.offset(20)
      oldest_viewed_jobs.destroy_all
    end
  end
end
