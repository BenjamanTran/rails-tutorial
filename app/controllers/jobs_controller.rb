# For top page
class JobsController < ApplicationController
  def index
    @lastest_jobs = Job.includes(:city).order(id: :desc).limit(5)
    @top_cities = City.order(count_job: :desc).limit(9)
    @top_industry = Industry.order(count_job: :desc).limit(9)
    @total_job = Job.count
  end

  def search
    @search = Job.search do
      keywords(params[:search])
      paginate page: params[:page], per_page: 20
      with(:work_name)
    end
  end
end
