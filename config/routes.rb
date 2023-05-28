Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: "users/registrations", confirmations: "users/confirmations", sessions: "users/sessions" }, path: "", path_names: { sign_up: "register/1" }
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"
  # get "/jobs/search", to: "jobs#search"
  resources :jobs
  root "jobs#index"
  resources :cities, only: :index
  resources :industries, only: :index
  get "/detail/:id" => "jobs#show", :as => :detail_job
  get "/jobs/city/:id" => "jobs#show_for_city", :as => :city_show_job
  get "/jobs/industry/:id" => "jobs#show_for_industry", :as => :industry_show_job
end
