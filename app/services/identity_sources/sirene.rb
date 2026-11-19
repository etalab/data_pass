class IdentitySources::Sirene
  ATTRIBUTE_NAMES = %i[state siret siren legal_name legal_form legal_category_code naf public_sector address].freeze
  DIFFUSIBLE = 'sirene'.freeze
  NON_DIFFUSIBLE = 'non_diffusible'.freeze
  PENDING = 'sirene_pending'.freeze
  UNAVAILABLE = 'sirene_unavailable'.freeze
  RETRIEVED = [DIFFUSIBLE, NON_DIFFUSIBLE].freeze
  STATES = [*RETRIEVED, PENDING, UNAVAILABLE].freeze

  def refresh(organization)
    previous_insee_update = organization.last_insee_payload_updated_at

    UpdateOrganizationINSEEPayload.call(
      organization:,
      force_insee_refresh: true,
      tolerate_insee_entity_not_found: true
    )

    organization.last_insee_payload_updated_at != previous_insee_update
  end

  def attributes(organization)
    @organization = organization

    if organization.insee_payload.blank?
      ATTRIBUTE_NAMES.index_with(nil).merge(state: state_without_payload, siret: organization.siret)
    elsif diffusible?
      identity.merge(state: DIFFUSIBLE, address:)
    else
      identity.merge(state: NON_DIFFUSIBLE, address:)
    end
  end

  private

  attr_reader :organization

  def identity
    {
      siret: organization.siret,
      siren: organization.insee_payload.dig('etablissement', 'siren'),
      legal_name:,
      legal_form: legal_form,
      legal_category_code: organization.legal_category_code,
      naf: organization.decorate.code_naf_with_libelle,
      public_sector: public_sector,
    }
  end

  def diffusible?
    organization.etablissement_diffusible?
  end

  def legal_name
    organization.name unless organization.name.include?(Organization::INSEE_WITHHELD_VALUE)
  end

  def legal_form
    CategorieJuridique.find(organization.legal_category_code).libelle
  rescue StaticApplicationRecord::EntryNotFound
    organization.legal_category_code
  end

  def state_without_payload
    organization.insee_consecutive_failures.to_i.positive? ? UNAVAILABLE : PENDING
  end

  def public_sector
    classification = PublicSectorClassification.new(organization)

    classification.public_sector?.to_s if classification.known?
  end

  def address
    postal_address = INSEEPostalAddress.new(organization.insee_payload.dig('etablissement', 'adresseEtablissement'))

    postal_address.to_s if postal_address.known?
  end
end
