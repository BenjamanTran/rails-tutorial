Rails.application.routes.draw do

  get '/jobs/search', to: 'jobs#search'
  resources :jobs
  root "jobs#index"
end

