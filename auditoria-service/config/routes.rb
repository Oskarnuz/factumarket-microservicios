Rails.application.routes.draw do
  namespace :api do
    resources :auditoria, only: [:index, :show, :create]
  end

  # Health check endpoint
  get '/health', to: proc { [200, {}, ['OK']] }
end
