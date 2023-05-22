class CitiesController < ApplicationController
  def index
    @city_list = City.all.where.not(name: "Khac").order(count_job: :desc)
    @orther_city = City.find_by(name: "Khac")
  end

  def show
    city = City.friendly.find(params[:id])
    @name_city=city.name
    @jobs_in_city = Job.search do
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
  end
end
