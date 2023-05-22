class IndustriesController < ApplicationController
    def index
        @industries=Industry.all.page(params[:page]).per(28)
    end
    def show
        industry = Industry.friendly.find(params[:id])
        @name_industry=industry.name
        @jobs_in_industry = Job.search do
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
      end
end