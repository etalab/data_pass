# DPP-209 — étape « Les utilisations prévues » du registre wallet
#
# Compte : dem-wallet-usages@yopmail.com (Noé), Ville de Clamart. Trois
# brouillons, étapes 1 et 2 remplies, à rouvrir depuis « Mes demandes » :
#
# - « Recette sans utilisation » : étape 3 vide, pour le parcours principal
#   (ajouter une utilisation, le catalogue, cocher des données, l’aperçu).
# - « Recette deux utilisations » : « Vérifier la majorité » (permis de
#   conduire, plus de 18 ans) et « Ouvrir un compte client » (PID : nom,
#   prénoms, date de naissance, adresse), qui a sa propre politique de
#   confidentialité. Choix de l’utilisation dans l’aperçu, récapitulatif.
# - « Recette à corriger » : finalité « --- », date de début passée, PID sans
#   donnée cochée, date de fin égale à la date de début.
#
# Le catalogue contient le PID et le permis de conduire mobile (relevé manuel
# de la 205, chargé par les seeds).

noe = User.create!(
  email: 'dem-wallet-usages@yopmail.com',
  given_name: 'Noé',
  family_name: 'Utilisations wallet',
  job_title: 'Chef de projet numérique',
  phone_number: '0199000145'
)
noe.add_to_organization(
  Organization.find_by!(legal_entity_id: '21920023500014', legal_entity_registry: 'insee_sirene'),
  current: true,
  verified: true,
  identity_federator: 'pro_connect',
  identity_provider_uid: IdentityProvider::PRO_CONNECT_IDENTITY_PROVIDER_UID
)

pid = WalletRegistry::Rulebook.available.find_by!(identifier: 'pid')
driving_licence = WalletRegistry::Rulebook.available.find_by!(identifier: 'mdl')

dpp209_draft = lambda do |name, identifier|
  request = AuthorizationRequest::RegistreWallet.create!(
    form_uid: 'registre-wallet',
    applicant: noe,
    organization: noe.current_organization,
    wallet_privacy_policy_url: 'https://www.clamart.fr/confidentialite',
    wallet_support_email: 'contact@clamart.fr',
    wallet_not_registered_elsewhere: true,
    wallet_service_name: name,
    wallet_service_identifier: identifier,
    wallet_service_description: 'Location de vélos en libre-service dans la ville de Clamart.'
  )
  request.wallet_service_name_proof.attach(
    io: StringIO.new("%PDF-1.4\n1 0 obj << /Type /Catalog >> endobj\ntrailer << /Root 1 0 R >>\n%%EOF\n"),
    filename: 'justificatif-du-nom.pdf',
    content_type: 'application/pdf'
  )
  request
end

dpp209_add_use = lambda do |request, attributes, selection|
  use = request.wallet_intended_uses.build(attributes)
  selection.each do |rulebook, identifiers|
    use.add_attestation(rulebook).selected_claim_ids = rulebook.claims.where(identifier: identifiers).ids
  end
end

start_date = Date.current + 30
majority = {
  name: 'Vérifier la majorité',
  purpose: 'Vérifier que vous avez plus de 18 ans avant de vous louer un vélo.',
  start_date:
}
customer_account = {
  name: 'Ouvrir un compte client',
  purpose: 'Créer votre compte client et établir le contrat de location à votre nom.',
  privacy_policy_url: 'https://www.clamart.fr/confidentialite-location',
  start_date:
}

dpp209_draft.call('Recette sans utilisation', 'recette-sans-utilisation')

two_uses = dpp209_draft.call('Recette deux utilisations', 'recette-deux-utilisations')
dpp209_add_use.call(two_uses, majority, driving_licence => %w[age_over_18])
dpp209_add_use.call(two_uses, customer_account, pid => %w[family_name given_name birth_date resident_address])
two_uses.save!

to_correct = dpp209_draft.call('Recette à corriger', 'recette-a-corriger')
dpp209_add_use.call(to_correct, majority.merge(purpose: '---', start_date: Date.new(2026, 1, 1)), driving_licence => %w[age_over_18])
dpp209_add_use.call(to_correct, customer_account.merge(end_date: start_date), pid => [])
to_correct.save!
