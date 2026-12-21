# DPP-491 — décisions du vérificateur du registre wallet
#
# Le réglage wallet_registry_verifier_decisions_open est coupé par défaut :
# sans lui, le bouton « Inscrire l’organisation » des demandes de DPP-295 et
# DPP-297 est remplacé par une alerte et la route d’inscription est refusée.
# Les scripts de db/seeds/sandbox ne tournent qu’en développement et en bac à
# sable : ouvrir le réglage ici n’ouvre rien en production.

Setting.set(:wallet_registry_verifier_decisions_open, 'true')
