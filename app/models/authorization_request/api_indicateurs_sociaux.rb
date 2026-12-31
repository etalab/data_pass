class AuthorizationRequest::APIIndicateursSociaux < AuthorizationRequest
  SANS_FILTRE_SCOPES = %w[
    pyramide_ages_sans_filtre
    turnover_sans_filtre
    remuneration_sans_filtre
  ].freeze

  include AuthorizationExtensions::BasicInfos
  include AuthorizationExtensions::PersonalData
  include AuthorizationExtensions::CadreJuridique
  include AuthorizationExtensions::GDPRContacts

  add_attributes :date_prevue_mise_en_production,
    :indicateurs_sans_filtre_justification,
    :volumetrie_approximative

  add_scopes(validation: {
    presence: true, if: -> { need_complete_validation?(:scopes) }
  })

  validates :indicateurs_sans_filtre_justification, presence: true, if: -> { need_complete_validation?(:scopes) && sans_filtre_scopes_selected? }

  contact :contact_metier, validation_condition: ->(record) { record.need_complete_validation?(:contacts) }

  add_checkbox :authority_to_bind_organization_confirmed

  def skip_data_protection_officer_informed_check_box?
    true
  end

  def sans_filtre_scopes_selected?
    scopes.intersect?(SANS_FILTRE_SCOPES)
  end
end
