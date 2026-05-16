Rails.application.routes.draw do
  devise_for :users

  get "up" => "rails/health#show", as: :rails_health_check

  root "comments#index"

  resources :comments, only: [ :index, :create, :edit, :update, :destroy ]

  resources :notifications, only: [ :index ] do
    collection do
      patch :mark_all_as_read
    end
    member do
      patch :mark_as_read
    end
  end
end
