require "sidekiq/web"
require "sidekiq-cron"

Rails.application.routes.draw do
  root "dashboard#index"

  resources :repositories, only: [:index, :show]
  resources :languages,    only: [:index]
  resources :topics,       only: [:index]
  resources :commits,      only: [:index]

  # Trigger manual snapshot fetch
  namespace :admin do
    post :fetch_snapshot, to: "snapshots#create"
    mount Sidekiq::Web => "/sidekiq"
  end

  mount ActionCable.server => "/cable"

  # Health check for Heroku
  get "/up", to: proc { [200, {}, ["OK"]] }
end
