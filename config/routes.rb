# frozen_string_literal: true

Rails.application.routes.draw do
  devise_for :users, controllers: { registrations: 'users/registrations' }
  get 'up' => 'rails/health#show', as: :rails_health_check

  resource :locale, only: :update

  resources :invitations, only: [] do
    get :accept, on: :member
  end

  resources :teams, except: :destroy, param: :url_identifier do
    resources :team_members, module: :teams do
      resource :invitation, only: :create
      resources :absences, except: :show
      resources :upcoming_trainings, only: :index
      resources :change_requests, only: %i[index new create] do
        member do
          patch :accept
          patch :reject
          patch :withdraw
        end
      end
    end
    resources :team_optimization_rules, module: :teams, except: %i[new] do
      post :reset, on: :collection
      patch :reset, on: :member
    end
    resources :seasons, module: :teams do
      resources :training_sessions, except: :show
      resource :plan, only: :show
      resource :statistic, only: :show
      resource :release, only: %i[create destroy], controller: 'season_releases'
      resources :optimization_runs, only: :create
    end
  end

  namespace :v1, defaults: { format: 'json' } do
    resources :seasons, only: :show
    resources :training_seats, only: :update
  end

  get 'impressum', to: 'pages#imprint', as: :imprint
  get 'datenschutz', to: 'pages#privacy', as: :privacy

  root 'home#index'
end
