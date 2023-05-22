class JobsController < ApplicationController
  def index
    @lastest_jobs = Job.order(id: :DESC).limit(5)
    @top_cities = City.order(count_job: :DESC).limit(9)
    @top_industry = Industry.order(count_job: :DESC).limit(9)
    # @top_cities = solr_count_city
    @total_job = Job.count
    # industries = Industry.joins(:jobs).group(:name).count
    # @top_industry = industries.sort_by { |key, value| -value }.take(9)
  end

  def search
    @search = Job.search do
      keywords(params[:q])
      paginate :page => params[:page], :per_page => 20
    end
    @name_search=params[:q]
  end
end
