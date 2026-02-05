# frozen_string_literal: true

Rails.application.routes.draw do
  # API pour les entités principales
  resources :individuals
  resources :companies
  resources :shareholders, only: %i[index show new create destroy] do
    resources :share_purchases, shallow: true
  end

  # Route pour confirmer un achat
  patch "share_purchases/:id/confirm", to: "share_purchases#confirm", as: :confirm_share_purchase

  # Page d'accueil
  root "shareholders#index"

  # Health check
  get "up" => "rails/health#show", as: :rails_health_check
end
