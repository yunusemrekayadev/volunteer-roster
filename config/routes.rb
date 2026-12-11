Rails.application.routes.draw do
  get "up", to: "health#show"
  get "/", to: redirect("/tr")

  scope "(:locale)", locale: /en|tr/ do
    get "sign-in", to: "sessions#new", as: :sign_in
    post "sign-in", to: "sessions#create"
    post "demo", to: "sessions#demo", as: :demo_sign_in
    delete "sign-out", to: "sessions#destroy", as: :sign_out
    get "", to: "shifts#index", as: :board
    get "my-shifts", to: "shifts#mine", as: :my_shifts
    resources :shifts, only: %i[new create show] do
      resource :registration, only: %i[create destroy]
    end
  end
end
