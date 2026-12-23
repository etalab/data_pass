# DPP-478 — registre ouvert sur la page publique « Portefeuille européen »
#
# Aucun compte nécessaire. Sur /portefeuille-europeen, onglet « Organisations »,
# le bloc « Les étapes » renvoie vers le guide et la politique d’enregistrement,
# et le bouton devient « Enregistrer mon organisation ».
#
# Pour voir la page avant l’ouverture : Setting.unset(:european_wallet_registry_open)
Setting.set(:european_wallet_registry_open, 'true')
