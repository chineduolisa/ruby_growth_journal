Rails.application.routes.draw do
  # Login, sign-up, log out, forgot password (Devise)
  devise_for :users

  # Serves photos stored in the database (active_storage_db gem)
  mount ActiveStorageDB::Engine => "/active_storage_db"

  root "resources#index"
  get "dash-diary", to: "resources#diary", as: :dash_diary
  get "insights", to: "resources#insights", as: :insights
  get "areas/:slug", to: "resources#area", as: :area


  # Settings: /settings/edit (no ID in the address, so it's always YOUR settings)
  resource :settings, only: [ :edit, :update ] do
    patch :reset # "Reset to original bubbles"
  end

  resources :resources, only: [ :index, :show, :new, :create, :edit, :update, :destroy ]
end
