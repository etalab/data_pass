# Page « Réglages » de l’espace administrateur (/admin/reglages)
#
# Compte : admin-instructeur@yopmail.com.
#
# Trois réglages illustrent les cas de la page :
# - « Appels INSEE par minute » : surchargé en base (100 au lieu de 250), avec
#   deux changements au journal ;
# - « Clé d’API Brevo » : faux secret enregistré en base, dont la page ne montre
#   que le début (« sand… »). Il n’est posé que si aucune clé n’est lue par
#   ailleurs : une valeur en base l’emporterait sur la vraie clé de l’environnement ;
# - « Nom de l’API PISTE » : surchargé puis rendu à sa valeur héritée, la ligne
#   n’a plus de badge « Surchargé » et garde son journal.

admin = User.find_by!(email: 'admin-instructeur@yopmail.com')

change_setting = lambda do |key, value, reason|
  Admin::UpdateSetting.call!(admin:, setting_change: Setting::Change.new(entry: Setting::Entry.new(key), value:, reason:))
end

already_played = AdminEvent.exists?(name: AdminEvent::REASON_REQUIRED, reason: 'Recette : premier abaissement du quota')

unless already_played
  change_setting.call(:insee_calls_per_minute, '150', 'Recette : premier abaissement du quota')
  change_setting.call(:insee_calls_per_minute, '100', 'Recette : quota abaissé une seconde fois')
  change_setting.call(:brevo_api_key, 'sandbox-fausse-cle-brevo-0000', 'Recette : faux secret, sans valeur réelle') if Setting.raw_value_of(:brevo_api_key).blank?
  change_setting.call(:piste_api_name, 'CaptchEtat v3', 'Recette : essai du nouveau nom')

  Admin::ResetSetting.call!(
    admin:,
    setting_change: Setting::Change.new(entry: Setting::Entry.new(:piste_api_name), reason: 'Recette : retour au nom en vigueur')
  )
end
