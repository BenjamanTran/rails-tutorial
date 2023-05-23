class JobsController < ApplicationController
  def index
    @lastest_jobs = Job.order(id: :DESC).limit(5)
    @top_cities = City.order(count_job: :DESC).limit(9)
    @top_industry = Industry.order(count_job: :DESC).limit(9)
    @total_job = Job.count
    unless(params[:search].nil?)
      @search = Job.search do
        keywords(params[:search])
        paginate :page => params[:page], :per_page => 20
      end
      @name_search=params[:search]
      render 'search'
    end
  end 
end
