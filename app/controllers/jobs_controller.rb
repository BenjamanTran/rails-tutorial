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
    @name_search = params[:q]
  end

  def show_for_city
    city = City.friendly.find(params[:id])
    @name_search = city.name
    @search = Job.search do
      text = city.name.to_s
      if text == "Khác"
        fulltext "\"#{text}\"" do
          fields(:work_name, :company_province)
        end
      else
        fulltext "\"#{text}\""
      end
      paginate :page => params[:page], :per_page => 20
    end
    render "search"
  end

  def show_for_industry
    industry = Industry.friendly.find(params[:id])
    @name_search = industry.name
    @search = Job.search do
      text = industry.name
      if text == "Khác"
        fulltext "\"#{text}\"" do
          fields(:industry_name)
        end
      else
        fulltext "\"#{text}\""
      end
      paginate :page => params[:page], :per_page => 20
    end
    render "search"
  end
end

