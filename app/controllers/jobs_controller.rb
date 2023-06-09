class JobsController < ApplicationController
  def index
    @lastest_jobs = Job.order(id: :DESC).limit(5)
    @top_cities = City.order(count_job: :DESC).limit(9)
    @top_industry = Industry.order(count_job: :DESC).limit(9)
    @total_job = Job.count
  end

  def search_job
    @search = Job.search do
      keywords(params[:search])
      paginate :page => params[:page], :per_page => 20
    end
    @name_search = params[:search]
    render "search"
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
    find_favorited_and_applied_jobs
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

  def crawler
    agent = Mechanize.new
    page = agent.get "http://news.google.com"
    @post_array = []
    #Mỗi 1 post được bao bởi thẻ div esc-body
	list_post = page.search "div.esc-body"

    #Với mỗi post lấy được, tìm kiếm nội dung bên trong
    list_post.each_with_index do |post, num|
    	#Lấy nội dụng title
    	title = post.search("h2 span.titletext").text

        #Lấy description
        description = post.search("div.esc-lead-snippet-wrapper").text

        #Lấy đường link từ attributes của thẻ a
        link = post.at("h2 a").attributes["href"].text

        #Lấy link ảnh từ attributes của thẻ img
        image = post.at("img.esc-thumbnail-image").attributes["src"].text

        #Tạo hash và đưa vào mảng
        @post_array[num] ={title: title, description: description, link: link, image: image}
    end
  end

  private

  def find_favorited_and_applied_jobs
    if current_user.present?
      @jobs_id_favorite = Favorite.where(user_id: current_user.id).pluck(:job_id)
      @jobs_id_apply = Apply.where(user_id: current_user.id).pluck(:job_id)
    end
  end
end
