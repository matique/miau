Rails.application.routes.draw do
  resources :orders
  namespace :aa do
    resources :bbs
  end

  get "miau_test", to: "miau_test#index"
  get "miau_test/show", to: "miau_test#show"
  get "miau_test/admin", to: "miau_test#admin"
end
