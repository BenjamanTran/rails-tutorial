Rails.application.routes.draw do
  # Define your application routes per the DSL in https://guides.rubyonrails.org/routing.html

  # Defines the root path route ("/")
  # root "articles#index"
  get '/jobs/search', to: 'jobs#search'
  resources :jobs
  root "jobs#index"
  resources :cities, only: :index 
end
