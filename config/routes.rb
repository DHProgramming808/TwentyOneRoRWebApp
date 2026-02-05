Rails.application.routes.draw do

  mount ActionCable.server => '/cable'
  get "/play", to: "play#index"

  namespace :api do
    post 'auth/login', to: 'auth#login'
    post 'auth/register', to: 'auth#register'

    resources :tables, param: :code, only: [:create, :show] do # TODO evaluate if we need update as well
      post :join, on: :collection

      post "seats/:position/claim", to: "seats#claim"

      post :start, to: "games#start"
      post :action, to: "games#action"
    end
  end
end