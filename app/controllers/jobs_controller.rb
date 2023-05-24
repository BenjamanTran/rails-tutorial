class JobsController < ApplicationController
  def index
    @lastest_jobs = Job.order(id: :DESC).limit(5)
    @top_cities = City.order(count_job: :DESC).limit(9)
    @top_industry = Industry.order(count_job: :DESC).limit(9)
    @total_job = Job.count
    unless (params[:search].nil?)
      rs = Job.search do
        keywords(params[:search])
        paginate :page => params[:page], :per_page => 20
      end
      @name_search = params[:search]
      @search = search.hits.map { |hit| hit.highlight(:name).format }
      render "search"
    end
  end

  def show
    @job = Job.find(params[:id])
  end
end
