Rails.application.routes.draw do
  root 'jobs#index'
  resources :cities, only: :index
  resources :industries, only: :index
  resources :jobs do
    collection do
      get '/' => 'jobs#search_job', as: :search
      get '/city/:id', to: 'jobs#show_for_city', as: :show_for_city
      get '/industry/:id', to: 'jobs#show_for_industry', as: :show_for_industry
    end
  end
  get '/detail/:id', to: 'jobs#show', as: :detail_job
end
