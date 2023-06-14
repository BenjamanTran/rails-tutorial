Rails.application.routes.draw do
  get '/jobs/search', to: 'jobs#search'
  resources :jobs
  root 'jobs#index'
  resources :cities, only: :index
  resources :industries, only: :index
  resources :jobs do
    collection do
      get '/city/:id', to: 'jobs#show_for_city', as: :show_for_city
      get '/industry/:id', to: 'jobs#show_for_industry', as: :show_for_industry
    end
  end
end

