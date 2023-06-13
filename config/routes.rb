Rails.application.routes.draw do
  root "jobs#index"
  resources :cities, only: :index
  resources :industries, only: :index
  get "/jobs" => "jobs#search_job", :as => :search_job
  get "/jobs/city/:id" => "jobs#show_for_city", :as => :city_show_job
  get "/jobs/industry/:id" => "jobs#show_for_industry", :as => :industry_show_job
  get "/detail/:id" => "jobs#show", :as => :detail_job
end

