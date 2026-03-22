Rails.application.routes.draw do
  devise_for :users

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  namespace :api do
    namespace :v1 do
      resources :leads
      resource :settings, only: %i[show update]
      resources :lead_histories
      resources :tasks
      resources :postpone_histories
      resources :communication_logs
      resources :notifications, only: %i[index show update]
    end
  end
end
