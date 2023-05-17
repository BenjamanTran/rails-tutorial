class JobsController < ApplicationController
  def index
    @lastest_jobs = Job.order(id: :DESC).limit(5)
    @top_cities=solr_count_city
    @total_job = Job.count
    industries=Industry.joins(:jobs).group(:name).count
    @top_industry = industries.sort_by { |key, value| -value }.take(9)
  end

  def search
    @search = Job.search do
      keywords(params[:q])
      paginate :page => params[:page], :per_page => 20
    end
  end

  private 
  def solr_count_city
    city_list=City.all
    result={}
    city_list.each do |city|
      jobs_in_city= Job.search do
        fulltext city.name
      end
      result[city.name]=jobs_in_city.total
    end
    result.sort_by { |key, value| -value }.take(9)
  end

end
