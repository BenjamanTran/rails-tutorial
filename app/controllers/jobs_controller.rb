# For top page
class JobsController < ApplicationController
  def index
    @lastest_jobs = Job.includes(:city).order(id: :desc).limit(5)
    @top_cities = City.order(count_job: :desc).limit(9)
    @top_industry = Industry.order(count_job: :desc).limit(9)
    @total_job = Job.count
  end

  def search_job
    @name_search = params[:search]
    find_favorited_and_applied_jobs
    search(@name_search, '')
  end

  def show
    @job = Job.find(params[:id])
    if !current_user.nil?
      session[:job_id] = @job.id
      @apply_last = Apply.where("job_id= :job_id AND user_id = :user_id", { job_id: params[:id], user_id: current_user.id }).last
      @favorited = Favorite.find_by(job_id: params[:id], user_id: current_user.id)
      check_history = History.find_by(job_id: params[:id], user_id: current_user.id)
      check_history.destroy if check_history.present?
      if !@apply_last.nil?
        @check_applied = @apply_last.created_at > (Time.now - 3.month)
      elsif @favorited.nil?
        History.create(job_id: @job.id, user_id: current_user.id) if History.find_by(job_id: @job.id, user_id: current_user.id).nil?
      end
    end
  end

  def show_for_city
    city = City.friendly.find(params[:id])
    @name_search = city.name
    find_favorited_and_applied_jobs
    search(@name_search, 'work_name')
  end

  def show_for_industry
    industry = Industry.friendly.find(params[:id])
    @name_search = industry.name
    find_favorited_and_applied_jobs
    search(@name_search, 'industry_name')
  end

  private

  def search(text, field_string)
    @job_list = Job.search do
      unless field_string.blank?
        if text == 'Khác'
          fulltext "\"#{text}\"" do
            fields(field_string.to_sym)
          end
        else
          fulltext "\"#{text}\""
        end
      else
        fulltext text
      end
      paginate page: params[:page], per_page: 20
    end
    @search = @job_list.results
    @search = Job.includes(:city).where(id: @search.map(&:id))
    render 'search'
  end

  def find_favorited_and_applied_jobs
    if current_user.present?
      @jobs_id_apply = Apply.where(user_id: current_user.id).pluck(:job_id)
      session[:favorite_list] = Favorite.where(user_id: current_user.id).pluck(:job_id)
    end
  end
end
