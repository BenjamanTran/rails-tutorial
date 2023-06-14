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
  #USER
  devise_for :users, controllers: { registrations: 'users/registrations', confirmations: 'users/confirmations', sessions: 'users/sessions', passwords: 'users/passwords' }, path: '',
                     path_names: { sign_up: 'register/1', edit: 'register/3', sign_in: 'login' }
  get 'register/2', to: 'application#finish_email', as: 'register_step_two'
  devise_scope :user do
    get '/my', to: 'users#index', as: :my_page
    get '/my/info/', to: 'users#edit', as: :edit_current_user
    put '/my/info/', to: 'users#update', as: :update_current_user
    get '/forgot_password', to: 'users/passwords#new', as: :forgot_password
    get '/reset_password', to: 'users/passwords#edit', as: :edit_forgot_user_password
    put '/reset_password', to: 'users/passwords#update', as: :update_forgot_user_password
  end
  #APPLY
  get '/apply' => 'applies#new_apply', :as => :apply_job
  post '/confirm' => 'applies#confirm_apply', :as => :confirmation_apply
end
