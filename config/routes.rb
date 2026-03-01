Rails.application.routes.draw do
  resource :session
  resources :passwords, param: :token
  resource :registration, only: %i[ new create ], path: "sign_up", controller: "registrations"

  get "dashboard", to: "dashboard#index", as: :dashboard
  post "dashboard/sync", to: "dashboard#sync", as: :dashboard_sync

  resources :products, only: [] do
    member do
      post :boost
    end
  end

  get "products/:id", to: "marketplace#show", as: :marketplace_product

  # Reveal health status on /up that returns 200 if the app boots with no exceptions, otherwise 500.
  get "up" => "rails/health#show", as: :rails_health_check

  root "marketplace#index"
end
