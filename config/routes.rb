Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"
  # get "/jobs/search", to: "jobs#search"
  resources :jobs
  root "jobs#index"
  resources :cities, only: :index
  resources :industries, only: :index
  get "/jobs/city/:id" => "cities#show", :as => :city_show_job
  get "/jobs/industry/:id" => "industries#show", :as => :industry_show_job
  get "detail/:id" => "jobs#show", :as => :detail_job
end
