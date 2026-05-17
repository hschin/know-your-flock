Rails.application.routes.draw do
  devise_for :users

  resources :services do
    resources :photos, only: [ :create, :update ], controller: "services/photos"
  end

  namespace :settings do
    resource :vision_provider, only: [ :edit, :update ]
  end

  root to: "services#index"

  get "up" => "rails/health#show", as: :rails_health_check
end
