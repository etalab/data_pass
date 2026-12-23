Rails.application.routes.draw do
  root 'pages#home'

  get 'up', to: 'rails/health#show', as: :rails_health_check

  get 'connexion', to: 'pages#connexion', as: :connexion

  get 'auth/proconnect_dirigeant/callback', to: 'dirigeant_verifications#create'
  get 'auth/:provider/callback', to: 'sessions#create', constraints: { provider: /proconnect|mon_compte_pro/ }
  get 'auth/failure', to: 'sessions#failure'

  get 'local-sign-in', to: 'authenticated_user#bypass_login' unless Rails.env.production?

  get 'compte/deconnexion', to: 'sessions#destroy', as: :signout

  get 'verification-dirigeant', to: 'dirigeant_verifications#show', as: :dirigeant_verification

  get '/tableau-de-bord', to: 'dashboard#index', as: :dashboard
  get '/tableau-de-bord/:id', to: 'dashboard#show', as: :dashboard_show

  get '/enregistrements/:id', to: 'wallet_registrations#show', as: :wallet_registration

  get '/compte', to: 'profile#edit', as: :profile
  patch '/compte', to: 'profile#update'

  patch '/settings/notifications', to: 'notifications_settings#update', as: :notifications_settings

  get '/public/demandes/:id', to: 'public/authorization_requests#show', as: :public_authorization_request

  get '/demandes-instructeurs/:id/creer', to: 'claim_instructor_draft_requests#show', as: :claim_instructor_draft_request
  post '/demandes-instructeurs/:id/creer', to: 'claim_instructor_draft_requests#create'

  get '/desabonnement-notifications', to: 'notification_unsubscriptions#show', as: :notification_unsubscriptions
  post '/desabonnement-notifications', to: 'notification_unsubscriptions#create'

  get '/stats', to: 'stats#index', as: :stats
  get '/stats/filters', to: 'stats#filters', as: :stats_filters
  get '/stats/data', to: 'stats#data', as: :stats_data

  scope(path_names: { new: 'nouveau', edit: 'modifier' }) do
    namespace :user, path: 'usager' do
      resources :organizations, only: %i[index create], path: 'organisations' do
        member do
          get 'courant', action: :set_as_current, as: :set_as_current
        end
      end
    end

    resources :organizations, only: %i[new create show], path: 'organisations', param: :siret

    resources :authorization_requests, only: %w[show], path: 'demandes' do
      resources :messages, only: %w[index create], path: 'messages'
      resources :archive_authorization_requests, only: %w[new create], path: 'archiver', as: :archive
      resources :transfer_authorization_requests, only: %w[new create], path: 'transferer', as: :transfer
      resources :manual_transfer_authorization_requests, only: %w[new], path: 'demande-de-transfert', as: :manual_transfer
      resources :blocks, only: %w[edit update], path: 'blocs', controller: 'authorization_requests/blocks'
      resources :cancel_authorization_reopenings, only: %w[new create], path: 'annuler_reouverture', as: :cancel_reopening

      resources :authorizations, only: :index, path: 'habilitations'
      resources :authorization_request_events, only: :index, path: 'historique', as: :events
      resources :france_connected_authorizations, only: :index, path: 'habilitations-france-connectees'
    end

    resources :authorizations, only: :show, path: 'habilitations' do
      resources :messages, only: %w[index create], path: 'messages'
      resources :authorization_request_events, only: :index, path: 'historique', as: :events
      resources :authorizations, only: :index, path: 'associees', as: :related_authorizations
      resources :france_connected_authorizations, only: :index, path: 'habilitations-france-connectees'
    end

    resources :authorization_definitions, path: 'demandes', only: :index

    scope 'demandes/:authorization_definition_id', module: :authorization_definitions do
      resources :forms, only: %w[index], path: 'formulaires', as: :authorization_definition_forms
    end

    get '/demandes/:definition_id/nouveau', to: 'authorization_requests#new', as: :new_authorization_request
    get '/demandes/:definition/processing_time', to: 'authorization_request_stats#processing_time', as: :processing_time

    get '/demandes/:authorization_request_id/prochaine-etape', to: 'next_authorization_request_stage#new', as: :next_authorization_request_stage
    post '/demandes/:authorization_request_id/prochaine-etape', to: 'next_authorization_request_stage#create'

    get '/demandes/:authorization_request_id/annuler-prochaine-etape', to: 'cancel_next_authorization_request_stage#new', as: :cancel_next_authorization_request_stage
    post '/demandes/:authorization_request_id/annuler-prochaine-etape', to: 'cancel_next_authorization_request_stage#create'

    scope(path: 'formulaires/:form_uid') do
      get 'demande/nouveau', to: 'authorization_request_forms/introductions#show', as: :authorization_request_form_introduction

      resources :authorization_request_forms, only: %w[create show update], path: 'demande' do
        collection do
          get :new, path: 'commencer', as: :start
        end

        member do
          get :summary, as: :summary, path: 'résumé'
        end
      end

      scope 'demande/:authorization_request_id' do
        resources :build, controller: 'authorization_request_forms/build', only: %w[show update], path: 'etapes', as: 'authorization_request_form_build'
        resource :autosave, controller: 'authorization_request_forms/autosaves', only: %w[update], path: 'enregistrement-automatique', as: 'authorization_request_form_autosave'
        resource :identity_refresh, controller: 'authorization_request_forms/identity_refreshes', only: %w[create], path: 'identite', as: 'authorization_request_form_identity_refresh'

        scope constraints: { form_uid: 'registre-wallet' } do
          resources :wallet_intended_uses, controller: 'authorization_request_forms/wallet_intended_uses', only: %w[create destroy], path: 'utilisations-prevues', as: 'authorization_request_form_wallet_intended_uses'

          scope 'utilisations-prevues/:intended_use_id', as: 'authorization_request_form_wallet_intended_use' do
            resources :rulebooks, controller: 'authorization_request_forms/wallet_intended_use_rulebooks', only: %w[index create destroy], path: 'attestations'
          end
        end
        match 'soumission-dirigeant', to: 'wallet_registry/executive_submissions#create', as: 'wallet_registry_executive_submission', via: %i[post patch], constraints: { form_uid: 'registre-wallet' }
        get 'soumission-dirigeant/reconnexion', to: 'wallet_registry/executive_submissions#reconnect', as: 'reconnect_wallet_registry_executive_submission', constraints: { form_uid: 'registre-wallet' }
        get 'soumission-dirigeant/:nonce', to: 'wallet_registry/executive_submissions#complete', as: 'complete_wallet_registry_executive_submission', constraints: { form_uid: 'registre-wallet' }
      end

      resources :authorization_request_from_templates, only: %i[index create], path: 'templates'
    end

    get 'faq', to: 'pages#faq', as: :faq
    get 'portefeuille-europeen', to: 'pages#european_wallet', as: :european_wallet_page
    post 'lettre-information', to: 'newsletter_subscriptions#create', as: :newsletter_subscriptions, format: false
    get 'lettre-information/confirmation', to: 'newsletter_subscriptions#show', as: :newsletter_subscription_confirmation, format: false
    get 'accessibilite', to: 'pages#accessibilite', as: :accessibilite
    get 'plan_action_accessibilite', to: 'pages#plan_action_accessibilite', as: :plan_action_accessibilite
    get 'mentions-legales', to: 'pages#mentions_legales', as: :mentions_legales
    get 'politique-confidentialite', to: 'pages#politique_confidentialite', as: :politique_confidentialite

    get 'cgu_api_impot_particulier_bas', to: 'pages#cgu_api_impot_particulier_bas', as: :cgu_api_impot_particulier_bas
    get 'cgu_api_impot_particulier_prod', to: 'pages#cgu_api_impot_particulier_prod', as: :cgu_api_impot_particulier_prod

    get 'demandes/:id/reopen-from-external', to: 'external_reopen_authorization_requests#create'

    get 'redirect-from-v1/:id', to: 'redirect_from_v1#show', as: :redirect_from_v1

    resources :authorization_requests, only: [] do
      resources :authorizations, only: [] do
        resources :reopen_authorizations, only: %w[new create]
      end
    end
  end

  get '/instruction', to: redirect('/instruction/tableau-de-bord/demandes')
  get '/instruction/demandes', to: redirect('/instruction/tableau-de-bord/demandes')

  namespace :verification do
    get 'registre-wallet', to: 'wallet_registry#show', as: :wallet_registry
    get 'registre-wallet/enregistrements', to: 'processed_wallet_registry_requests#show', as: :processed_wallet_registry_requests
    get 'registre-wallet/:id', to: 'wallet_registry_requests#show', as: :wallet_registry_request
    post 'registre-wallet/:wallet_registry_request_id/controles', to: 'wallet_registry_identity_checks#create', as: :wallet_registry_request_identity_checks
    post 'registre-wallet/:wallet_registry_request_id/inscription', to: 'wallet_registry_registrations#create', as: :wallet_registry_request_registration
  end

  namespace :instruction do
    get '/tableau-de-bord/:id', to: 'dashboard#show', as: :dashboard_show

    resources :authorization_definitions, only: %i[index show], path: 'formulaires' do
      resource :blocks, only: :show, path: 'etapes', controller: 'authorization_definition_blocks'
      resources :forms, only: %i[index show], path: 'cas_d_usage', controller: 'forms'
      resources :emails, only: :index, path: 'emails_automatiques', controller: 'authorization_definition_emails'
    end

    resources :message_templates, only: %i[index new create edit update destroy], path: 'modeles-messages'

    resources :authorization_requests, only: %w[show], path: 'demandes' do
      resources :approve_authorization_requests, only: %w[new create], path: 'approuver', as: :approval
      resources :archive_authorization_requests, only: %w[new create], path: 'archiver', as: :archive
      resources :refuse_authorization_requests, only: %w[new create], path: 'refuser', as: :refusal
      resources :request_changes_on_authorization_requests, only: %w[new create], path: 'demande-de-modifications', as: :request_changes
      resources :revoke_authorization_requests, only: %w[new create], path: 'révoquer', as: :revocation
      resources :cancel_authorization_reopenings, only: %w[new create], path: 'annuler_reouverture', as: :cancel_reopening
      resources :cancel_next_authorization_request_stages, only: %w[new create], path: 'annuler_prochaine_etape', as: :cancel_next_stage
      resources :transfer_authorization_requests, only: %w[new create], path: 'transferer', as: :transfer

      resources :authorization_request_events, only: :index, path: 'historique', as: :events
      resources :authorizations, only: :index, path: 'habilitations'
      resources :france_connected_authorizations, only: :index, path: 'habilitations-france-connectees'

      resources :messages, only: %w[index create], path: 'messages'
    end

    resources :authorizations, only: [], path: 'habilitations' do
      resources :revoke_authorizations, only: %w[new create], path: 'révoquer', as: :revocation
    end

    resources :instructor_draft_requests, path: 'instructeurs-demandes', except: :show do
      collection do
        get :start, path: 'commencer'
      end

      resources :invite, only: %i[new create], controller: 'instructor_draft_requests/invite'
    end

    resources :user_rights, only: %i[index new create edit update destroy], path: 'gestion-des-droits' do
      member do
        get :confirm_destroy, path: 'confirmer-suppression'
      end
    end
  end

  get '/admin', to: 'admin#index', as: :admin

  namespace :admin do
    resources :whitelisted_verified_emails, only: %w[index new create], path: 'emails-verifies'
    resources :users_with_roles, only: %i[index new create edit update], path: 'utilisateurs-avec-roles'
    resource :impersonate, only: %i[new create destroy], controller: 'impersonate'
    resource :transfer_authorization_request, only: %i[new create], path: 'transferer-demande'
    resources :user_organization_verifications, only: %i[index], path: 'verifications-organisations'
    resources :mark_user_organization_as_verified, only: %i[new create edit update], path: 'marquer-verifie'
    resources :unmark_user_organization_as_verified, only: %i[destroy], path: 'retirer-verification'
    resources :habilitation_types, path: 'types-habilitation'
    resources :bans, only: %i[index new create destroy], path: 'bannissements' do
      member do
        get :confirm_destroy
      end
    end
    resources :data_providers, path: 'fournisseurs-donnees' do
      member do
        get :confirm_destroy
      end
    end
    resources :api_access_grants, only: %i[index new create], path: 'acces-api' do
      resource :revocation, only: %i[new create], path: 'revocation', controller: 'api_access_grant_revocations'
    end
    resources :user_rights, only: %i[index new create edit update destroy], path: 'gestion-des-droits' do
      member do
        get :confirm_destroy, path: 'confirmer-suppression'
      end
    end
  end

  %w[/api/oauth /api/v1/oauth].each do |path|
    use_doorkeeper scope: path do
      skip_controllers :applications, :authorized_applications
    end
  end

  get '/api-docs/v1.yaml', to: ->(_env) { [200, { 'Content-Type' => 'application/yaml', 'Content-Disposition' => 'inline;filename="datapass-v1.yaml"' }, [File.read(Rails.root.join('config/openapi/v1.yaml'))]] }, as: :open_api_v1

  get '/developpeurs', to: 'developers#index', as: :developers_root

  namespace :developers, path: 'developpeurs' do
    resources :oauth_applications, only: %i[index new create destroy], path: 'applications' do
      member do
        get :show_credentials
      end
    end
    get 'documentation', to: 'open_api#show'

    get 'tutoriels', to: 'tutorials#index', as: :tutorials
    get 'tutoriels/:slug', to: 'tutorials#show', as: :tutorial

    resources :webhooks, path: 'webhooks' do
      collection do
        get :documentation
      end

      member do
        post :enable, path: 'activer'
        post :disable, path: 'desactiver'
        post :regenerate_secret, path: 'regenerer-secret'
        get :show_secret, path: 'secret'
      end

      resources :webhook_attempts, only: %i[index show], path: 'tentatives' do
        member do
          post :replay, path: 'rejouer'
        end
      end
    end
  end

  namespace :api do
    resources :frontal, only: :index

    namespace :v1 do
      get '/me', to: 'credentials#me'

      resources :authorization_requests, path: 'demandes', only: %i[index show create update] do
        member do
          post :validate, path: 'valider'
          post :submit, path: 'soumettre'
        end

        resources :authorization_request_events, only: [:index], path: 'events', as: :events
      end

      resources :authorizations, path: 'habilitations', only: %i[index show]

      resources :authorization_definitions, path: 'definitions', only: %i[index show]

      resources :authorization_request_forms, path: 'definitions/:id/formulaires', only: %i[index]

      resources :webhooks, only: [] do
        resources :webhook_attempts, only: [:index], path: 'attempts', as: :attempts
      end
    end
  end

  get '/dgfip/export', to: 'dgfip/export#show', as: :dgfip_export

  if Rails.env.local?
    post '/dummy/valid/webhooks', to: ->(_env) { [200, { 'Content-Type' => 'application/json' }, [{ token_id: SecureRandom.hex(16) }.to_json]] }
    post '/dummy/invalid/webhooks', to: ->(_env) { [422, { 'Content-Type' => 'application/json' }, [{ hello: 'world' }.to_json]] }
  end

  mount Lookbook::Engine, at: '/lookbook' if Rails.env.development? || Rails.env.sandbox?

  mount LetterOpenerWeb::Engine, at: '/letter_opener' if Rails.env.development?

  mount GoodJob::Engine => '/workers'
  mount RailsPulse::Engine => '/rails_pulse'
end
