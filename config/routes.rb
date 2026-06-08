Rails.application.routes.draw do
  # Health check
  get "up" => "rails/health#show", as: :rails_health_check

  # Devise : sign_in, sign_up, password recovery, edit profile
  devise_for :users

  # Page d'accueil = liste des événements
  root to: "events#index"

  # Profil utilisateur (show seulement, on bloque le reste dans le controller)
  resources :users, only: [:show, :edit, :update]

  # Événements + participations
  resources :events do
    resources :attendances, only: [:new, :create, :index]
  end

  # Retour Stripe Checkout
  get "/checkout/success/:event_id", to: "attendances#success", as: :checkout_success
  get "/checkout/cancel/:event_id",  to: "attendances#cancel",  as: :checkout_cancel

  # === Dashboard administrateur ===
  namespace :admin do
    root to: "dashboard#index"
    resources :users
    resources :events
    # Validation d'événements (resource fictive sans model)
    resources :event_submissions, only: [:index, :show, :edit, :update]
  end
end
