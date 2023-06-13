Rails.application.routes.draw do
  root "jobs#index"
  resources :cities, only: :index
  resources :industries, only: :index
  get "/jobs" => "jobs#search_job", :as => :search_job
  get "/jobs/city/:id" => "jobs#show_for_city", :as => :city_show_job
  get "/jobs/industry/:id" => "jobs#show_for_industry", :as => :industry_show_job
  get "/detail/:id" => "jobs#show", :as => :detail_job
  #USER
  devise_for :users, controllers: { registrations: "users/registrations", confirmations: "users/confirmations", sessions: "users/sessions" }, path: "",
                     path_names: { sign_up: "register/1", edit: "register/3", sign_in: "login" }
  get "register/2", to: "application#finish_email", as: "register_step_two"
  authenticated :user do
    get '/my', to: 'users#index', as: :my_page
  end
end

