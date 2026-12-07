# ROUTES – the list of pages in my app
Rails.application.routes.draw do
  devise_for :users
  # Home page: the Purpose Compass.
  root "resources#index"


  # Dash Diary: every entry in one list.
  get "dash-diary", to: "resources#diary", as: :dash_diary


  # A page for each life area, e.g. /areas/health
  get "areas/:slug", to: "resources#area", as: :area


  # The journal pages: view one, new, save, edit, update, delete.
  resources :resources, only: [:index, :show, :new, :create, :edit, :update, :destroy]
end