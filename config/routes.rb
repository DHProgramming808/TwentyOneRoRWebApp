Rails.application.routes.draw do
  namespace :api do
    resources :tables, only: [:create, :show] do # TODO evaluate if we need update as well
      post :join, on: :collection
    end
  end
end
