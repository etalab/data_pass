# Image Docker de production (OPI Cloud)

`Dockerfile.production` construit l’image unique de DataPass pour production,
staging et sandbox : seul `RAILS_ENV` change. Elle prépare le passage sur
l’infrastructure OPI Cloud (Kubernetes) ; les VMs déployées par Ansible
(`etalab/very_ansible`, rôle `rails_app`) ne l’utilisent pas et ne changent pas.

Le `Dockerfile` et `bin/docker-entrypoint` voisins servent au développement
(docker-compose, `make`) : ils ne sont pas faits pour être déployés.

## Construire

```sh
docker build -f Dockerfile.production -t data_pass:production .
```

Le tag `data_pass` seul est celui de l’image de développement de
docker-compose : ne pas l’écraser.

Les assets sont précompilés pendant la construction, en production, sans base
ni credentials (`SECRET_KEY_BASE_DUMMY`). `.dockerignore` est une liste
blanche : aucune clé (`*.key`), aucun `.env*`, aucun export local n’entre dans
l’image. Les credentials chiffrées (`config/credentials/*.yml.enc`) y sont.

## Lancer

Une seule image, trois commandes :

| Rôle | Commande |
|---|---|
| Web (par défaut) | `bundle exec puma -C config/puma.rb`, port 3000 |
| Worker | `bundle exec good_job start` |
| Migrations | `bin/rails db:migrate` |

Le conteneur tourne en uid 1000, système de fichiers en lecture seule : seuls
`tmp/` et `log/` doivent être inscriptibles (volumes `emptyDir`). L’entrypoint
(`bin/docker-entrypoint-production`) y recrée les sous-dossiers de travail.

Sonde de vie et de disponibilité : `GET /up`, qui répond 200 en HTTP sans
session ni base, hors redirection HTTPS, vérification d’hôte et suivi
RailsPulse.

## Variables d’environnement

À fournir :

| Variable | Rôle |
|---|---|
| `RAILS_ENV` | `production` (défaut), `staging` ou `sandbox` |
| `RAILS_MASTER_KEY` | clé des credentials de l’environnement |
| `DATABASE_URL` | base PostgreSQL |
| `REDIS_URL` | Redis (Kredis, Action Cable, limite de débit publique) |

Posées par l’image, à ne changer qu’en connaissance de cause :

| Variable | Effet |
|---|---|
| `RAILS_LOG_TO_STDOUT` | journal Rails sur la sortie standard |
| `LOGSTASHER_TO_STDOUT` | événements JSON de logstasher sur la sortie standard, au lieu de `log/logstash_<env>.log` |
| `RAILS_ASSUME_SSL` | le proxy termine le TLS : les requêtes HTTP sont tenues pour HTTPS |
| `BOOTSNAP_READONLY` | cache bootsnap précalculé dans l’image, jamais réécrit |

| `WEB_CONCURRENCY` | `0` : Puma en mode simple, un seul processus par pod ; la montée en charge passe par les réplicas |

Optionnelles : `LOGSTASHER_SOURCE` (champ `source` des événements,
`datapass_reborn_<env>_<hostname>` par défaut), `RAILS_MAX_THREADS`, `RAILS_LOG_LEVEL`, `ACTION_CABLE_CHANNEL_PREFIX`.

## Stockage des fichiers (S3)

Le service Active Storage s’appelle toujours `:ovh`, nom rattaché aux blobs
existants. Il accepte tout stockage compatible S3, réglé par des clés
optionnelles des credentials :

```yaml
s3_endpoint: "https://…"           # défaut : https://s3.<ovh_region>.io.cloud.ovh.net/
s3_region: "…"                     # défaut : ovh_region
s3_force_path_style: true          # défaut : false
s3_request_checksum_calculation: when_required  # défaut : when_supported
```

Les identifiants et le bucket restent `ovh_access_key_id`, `ovh_secret_key` et
`ovh_bucket_name`. Sans ces nouvelles clés, rien ne change.
`s3_force_path_style` et `when_required` sont les réglages probablement
nécessaires sur Outscale, non vérifiés contre un vrai bucket.
