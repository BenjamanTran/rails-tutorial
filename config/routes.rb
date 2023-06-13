Rails.application.routes.draw do
  get "/jobs/search", to: "jobs#search"
  resources :jobs
  root "jobs#index"
  resources :cities, only: :index
  resources :industries, only: :index
  get "/jobs/city/:id" => "jobs#show_for_city", :as => :city_show_job
  get "/jobs/industry/:id" => "jobs#show_for_industry", :as => :industry_show_job
end

