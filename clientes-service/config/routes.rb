Rails.application.routes.draw do
  namespace :api do
    resources :clientes, only: [:index, :show, :create]
  end

  get '/health', to: proc { [200, {}, ['OK']] }
end
