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
  # USER
  devise_for :users,
             controllers: { registrations: 'users/registrations', confirmations: 'users/confirmations',
                            sessions: 'users/sessions', passwords: 'users/passwords' },
             path: '', path_names: { sign_up: 'register/1', edit: 'register/3', sign_in: 'login' }
  get 'register/2', to: 'application#finish_email', as: 'register_step_two'
  devise_scope :user do
    get '/my', to: 'users#index', as: :my_page
    get '/my/info/', to: 'users#edit', as: :edit_current_user
    put '/my/info/', to: 'users#update', as: :update_current_user
    get '/forgot_password', to: 'users/passwords#new', as: :forgot_password
    get '/reset_password', to: 'users/passwords#edit', as: :edit_forgot_user_password
    put '/reset_password', to: 'users/passwords#update', as: :update_forgot_user_password
  end
  # APPLY
  get '/apply' => 'applies#new_apply', :as => :apply_job
  post '/apply' => 'applies#create_apply', :as => :create_apply
  get '/confirm', to: 'applies#show_confirm', as: :show_confirm_apply
  post '/confirm', to: 'applies#submit_apply', as: :submit_apply
  get '/done', to: 'applies#done_apply', as: :done_apply
  get '/my/jobs', to: 'applies#index'
  # FAVORITE
  resources :favorites, only: %i[destroy index] do
    collection do
      post '/set_favorite', to: 'favorites#set_favorite', defaults: { format: 'js' }, as: :set_favorite
      delete '/favorites', to: 'favorites#destroy', default: { format: :js }, as: :un_favorite
    end
  end
  get '/history', to: 'histories#index'
  # ADMIN
  scope :admin do
    get '/login', to: 'admins#new'
    post '/login', to: 'admins#create'
    get '/applies', to: 'admins#index'
    delete '/logout', to: 'admins#destroy'
    get '/show_infor', to: 'admins#show'
    get '/download_csv', to: 'admins#download'
  end
  # match '*path', to: 'application#not_found', via: :all
end
