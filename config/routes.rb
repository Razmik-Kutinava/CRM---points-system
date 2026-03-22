# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users

  get "login", to: redirect("/users/sign_in")

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  # Can be used by load balancers and uptime monitors to verify that the app is live.
  get "up" => "rails/health#show", as: :rails_health_check

  root "dashboard#show"
  get "dashboard", to: "dashboard#show"

  resources :leads do
    member do
      patch :take
    end
    resources :communication_logs, only: [:create]
  end

  resources :tasks do
    member do
      patch :complete
    end
  end

  resource :setting, only: %i[show update], path: "settings"

  resources :notifications, only: %i[index update]

  namespace :api do
    namespace :v1 do
      resources :leads
      resource :settings, only: %i[show update]
      resources :lead_histories
      resources :tasks do
        member do
          patch :complete
        end
      end
      resources :postpone_histories
      resources :communication_logs
      resources :notifications, only: %i[index show update]
    end
  end
end
