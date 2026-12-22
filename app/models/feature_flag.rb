module FeatureFlag
  WALLET_REGISTRY_OPEN = ->(**) { !Rails.env.production? || Setting.fetch(:european_wallet_registry_open) }

  RULES = {
    depot_dossier_mariage: ->(**) { !Rails.env.production? },
    proconnect_dirigeant: WALLET_REGISTRY_OPEN,
    registre_wallet: WALLET_REGISTRY_OPEN,
    wallet_registry_verifier_decisions: ->(**) { Setting.fetch(:wallet_registry_verifier_decisions_open) },
    authorization_definitions: ->(user: nil, **) { user&.admin? || Rails.env.test? },
    european_wallet_registry_open: ->(**) { Setting.fetch(:european_wallet_registry_open) }
  }.freeze

  def self.enabled?(name, **context)
    rule = RULES[name.to_sym]

    rule.nil? || rule.call(**context)
  end
end
