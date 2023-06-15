# For top page
class JobsController < ApplicationController
  def index
    @lastest_jobs = Job.includes(:city).order(id: :desc).limit(5)
    @top_cities = City.order(count_job: :desc).limit(9)
    @top_industry = Industry.order(count_job: :desc).limit(9)
    @total_job = Job.count
  end

  def search_job
    @job_list = Job.search do
      keywords(params[:search])
      paginate page: params[:page], per_page: 20
    end
    @search = @job_list.results
    @search = Job.includes(:city).where(id: @search.map(&:id))
    @name_search = params[:search]
    render "search"
  end

  def show
    @job = Job.find(params[:id])
    session[:job_id] =@job.id
  end

  def show_for_city
    city = City.friendly.find(params[:id])
    @name_search = city.name
    @job_list = Job.search do
      text = city.name.to_s
      if text == "Khác"
        fulltext "\"#{text}\"" do
          fields(:work_name, :company_province)
        end
      else
        fulltext "\"#{text}\""
      end
      paginate page: params[:page], per_page: 20
    end
    @search = @job_list.results
    @search = Job.includes(:city).where(id: @search.map(&:id))
    render "search"
  end

  def show_for_industry
    industry = Industry.friendly.find(params[:id])
    @name_search = industry.name
    @job_list = Job.search do
      text = industry.name
      if text == "Khác"
        fulltext "\"#{text}\"" do
          fields(:industry_name)
        end
      else
        fulltext "\"#{text}\""
      end
      paginate page: params[:page], per_page: 20
    end
    @search = @job_list.results
    @search = Job.includes(:city).where(id: @search.map(&:id))
    render "search"
  end
end
