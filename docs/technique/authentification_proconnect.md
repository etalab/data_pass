# Authentification des agents via ProConnect

Ce document décrit le processus complet d'authentification d'un agent sur DataPass.
Il couvre le flux ProConnect (actuel), la chaîne de traitement côté DataPass, la gestion
de session, la déconnexion, les mécanismes de sécurité, et le provider legacy MonComptePro.

> Ce document se lit à deux niveaux. La section **« Le principe en bref »** ci-dessous donne
> une vue d'ensemble accessible sans connaissance technique. Les sections suivantes entrent
> dans le détail du code et s'adressent aux développeurs. Un **glossaire** est disponible en
> fin de page.

## Le principe en bref

DataPass ne gère pas lui-même l'authentification des agents : il la délègue entièrement à
ProConnect. ProConnect joue le rôle de fédérateur d'identité — une porte d'entrée unique qui
s'appuie, selon l'agent, sur le fournisseur d'identité adéquat (l'annuaire de son ministère,
ProConnect-Identité pour les agents sans annuaire dédié, etc.), choisi d'après le domaine de
son email.

Le déroulé est le suivant :

- L'agent demande à se connecter à DataPass, qui le redirige vers ProConnect.
- ProConnect vérifie son identité auprès du bon fournisseur. DataPass exige une identité vérifiée
  (niveau `eidas1-mfa` au moins) et une double authentification, et contrôle au retour que ce niveau
  est atteint. DataPass ne voit jamais le mot de passe de l'agent.
- Une fois l'agent authentifié, ProConnect renvoie à DataPass une preuve d'identité, que
  DataPass échange en arrière-plan contre les informations de l'agent : nom, email, et surtout
  le SIRET de l'organisation où il travaille.
- DataPass en déduit trois choses : qui est l'agent, dans quelle organisation il travaille, et
  si ce lien peut être considéré comme vérifié. Il ouvre alors une session applicative courte,
  alignée sur ProConnect.
- La session suit un modèle à **plafond absolu de 12 h** : `expires_at` est fixé à la connexion
  (`signed_in_at + 12 h`) et n'est jamais prolongé. Au-delà de 12 h — ou après une déconnexion
  — le parcours complet recommence. Cet alignement sur les 12 h de ProConnect réduit la fenêtre
  d'exposition (poste partagé, cookie volé).

Les sections suivantes détaillent l'implémentation de ce parcours.

## Vue d'ensemble

```mermaid
flowchart LR
    N["Navigateur de l'agent"] <--> DP["DataPass (app Rails)"]
    DP <--> PC["ProConnect (le fédérateur d'identité)"]
    PC <--> FI["Fournisseur d'Identité réel<br/>ex: ministère, MonComptePro"]
```

Idée centrale : **DataPass ne gère aucun mot de passe.** Il délègue la preuve d'identité à
ProConnect, qui est un *fédérateur* : un seul bouton « ProConnect » côté DataPass, mais
plusieurs fournisseurs d'identité (FI) derrière (l'IdP d'un ministère, ProConnect-Identité
ex-MonComptePro pour les agents sans IdP dédié, etc.). ProConnect choisit le bon FI selon le
domaine de l'email de l'agent.

Le protocole est **OpenID Connect (OIDC)**, dans sa variante « Authorization Code Flow ».

## Première connexion

```mermaid
sequenceDiagram
    autonumber
    participant N as Navigateur
    participant DP as DataPass
    participant PC as ProConnect
    participant FI as Fournisseur d'Identité

    N->>DP: POST /auth/proconnect (clic sur le bouton)
    Note over DP: Découvre les endpoints ProConnect<br/>Génère state + nonce
    DP-->>N: Redirige vers ProConnect<br/>client_id, redirect_uri, scope, state, nonce,<br/>claims (acr eidas1-mfa ou plus, essentiel)
    N->>PC: authorization_endpoint
    PC->>FI: Demande d'authentifier l'agent
    FI-->>N: L'agent s'authentifie avec double authentification<br/>(MFA du FI, TOTP ProConnect Identité ou code par email)<br/>+ FranceConnect pour ProConnect Identité
    PC-->>N: Redirige vers /auth/proconnect/callback?code=XXX&state=…
    N->>DP: GET /auth/proconnect/callback
    Note over DP: Vérifie le state. error= ? → échec
    DP->>PC: Échange code → tokens (back-channel, client_secret)
    PC-->>DP: access_token + id_token + refresh_token
    DP->>PC: GET jwks_uri (clés publiques)
    Note over DP: Vérifie l'id_token : signature,<br/>iss, aud, exp, nonce
    DP->>PC: GET userinfo (Bearer access_token)
    PC-->>DP: Infos de l'agent (un JWT)
    Note over DP: Vérifie l'acr de l'id_token (eidas1-mfa ou plus ?)<br/>Crée user + organisation<br/>+ session DataPass
    DP-->>N: Redirige vers le dashboard (connecté)
```

Étapes détaillées :

1. **Départ.** L'agent clique sur le bouton (`_pro_connect.html.erb` →
   `POST /auth/proconnect`). La gem `omniauth-proconnect` intercepte cette route. Elle
   interroge ProConnect pour découvrir ses endpoints (`discover_endpoint!` sur
   `.well-known/openid-configuration`), génère un `state` et un `nonce` stockés en session.
2. **Redirection.** La gem renvoie le navigateur vers l'`authorization_endpoint` de
   ProConnect avec `client_id`, `redirect_uri`, `scope`, `state`, `nonce`, et un paramètre
   `claims` qui exige une identité vérifiée et une double authentification (voir « L'identité
   vérifiée et la double authentification obligatoires » plus bas).
3. **Authentification chez ProConnect.** L'agent choisit son organisation, s'authentifie, puis
   valide sa double authentification. DataPass ne voit rien de cette étape.
4. **Retour avec un code.** ProConnect renvoie le navigateur vers
   `/auth/proconnect/callback` avec un `code` à usage unique et le `state`. DataPass vérifie
   d'abord que le `state` correspond à celui qu'il avait émis (`valid_state?`), même pour une
   erreur : sans cela, un simple appel de l'URL créerait une alerte Sentry. Si ProConnect renvoie
   un paramètre `error` à la place du `code` (usager qui abandonne, erreur côté ProConnect),
   DataPass s'arrête là, sans tenter d'échange.
5. **Échange code → tokens (back-channel).** Le `code` seul est inutile. DataPass rappelle
   ProConnect **de serveur à serveur** (le navigateur n'est pas dans la boucle), avec son
   `client_secret`, pour échanger le code contre des tokens (`access_token`, `id_token`,
   `refresh_token`). Seul l'`id_token` est gardé en session (`omniauth.pc.id_token`), pour
   l'`id_token_hint` de la déconnexion : l'`access_token` ne sert qu'au `userinfo` de ce retour et
   reste en mémoire, le `refresh_token` est ignoré. La session tient dans un cookie de 4 Ko, et un
   jeton y coûte environ deux fois sa taille (chiffrement puis encodage). L'`id_token` est ensuite vérifié
   (`verified_id_token_claims`) : signature avec les clés publiées sur le `jwks_uri` de la
   découverte, en RS256. **Temporairement**, HS256 est aussi accepté, vérifié avec notre
   `client_secret` seulement : l'application ProConnect de production signe en HS256, et seul le
   support ProConnect peut la passer en RS256. Chaque algorithme a sa clé (jamais une clé publique
   comme secret HMAC), et l'algorithme reçu est journalisé à chaque connexion
   (`[ProConnect] id_token signed with …`), pour voir quand la production bascule. Le commit qui
   accepte HS256 est à annuler à ce moment-là. Tout autre algorithme est refusé (`invalid_id_token`,
   avec l'algorithme reçu dans le message remonté à Sentry). Émetteur (`iss`) égal à celui de la découverte, audience
   (`aud`) contenant notre `client_id`, expiration (`exp`) future à 10 secondes près (tolérance
   d'horloge), et `nonce` égal à celui de la session (supprimé après usage).
6. **Récupération des infos agent.** DataPass appelle le `userinfo_endpoint` avec
   l'`access_token`. Particularité ProConnect : la réponse est un **JWT** (jeton signé), pas
   du JSON brut. Il est décodé dans `@userinfo`. Claims utiles : `sub` (identifiant unique),
   `email`, `given_name`, `usual_name`, `siret`, `idp_id` (quel FI a servi), `phone_number`.
   Le `sub` de userinfo doit être celui de l'`id_token`. L'`acr`, l'`amr`, le `sid` (session
   ProConnect) et l'`auth_time` de l'`id_token` vérifié sont exposés à côté, dans `extra` du
   hash OmniAuth, quand ProConnect les envoie. ProConnect n'envoie le `sid` que s'il est
   demandé, et garantit alors sa présence : la vérification du dirigeant le demande dans ses
   `claims`, et échoue (`CheckProConnectDirigeantSession`) s'il manque.

Chaque contrôle qui échoue appelle `fail!` avec un motif (`proconnect_refusal` pour une connexion
refusée en `access_denied` ou `invalid_request`, `proconnect_error` pour les autres erreurs de
ProConnect et toutes celles de la certification dirigeant, `csrf_detected`,
`token_exchange_failed`, `invalid_id_token`). `OmniAuth::FailureReporter` journalise le motif,
puis redirige vers `/auth/failure` (`sessions#failure`). `invalid_id_token` et
`token_exchange_failed`, qui signalent un problème chez nous ou chez ProConnect, partent
dans Sentry en `warning`, avec les erreurs renvoyées par ProConnect à la connexion
(`proconnect_refusal`, `proconnect_error`), pour voir si des agents sont bloqués par le niveau exigé.
`csrf_detected` (qu'un visiteur anonyme peut provoquer) et les erreurs de la certification dirigeant
(dont le refus attendu) ne sont que journalisés, en `info`. Pour une erreur de ProConnect, le code
`error` venu de la requête n'est gardé que s'il a la forme d'un code OAuth (`unknown` sinon), et
`error_description` est tronqué à 200 caractères.
7. **Construction côté DataPass.** Voir la section suivante.

## Traitement côté DataPass (étape 7)

Le `SessionsController#create` reçoit le callback OmniAuth, aiguille vers
`create_from_proconnect`, vérifie le niveau `acr` (voir plus bas), puis appelle l'organizer
`AuthenticateUserThroughProConnect` :

```mermaid
flowchart TD
    B["before — idp_id, identity_federator,<br/>lien de confiance (siret_verified ?)"]
    B --> S1["1. FindOrCreateOrganizationThroughProConnect<br/>cherche/crée l'organisation via le SIRET"]
    S1 --> S2["2. UpdateOrganizationINSEEPayload<br/>enrichit avec les données INSEE Sirene"]
    S2 --> S3["3. FindOrCreateUserThroughProConnect<br/>cherche/crée l'agent via l'email"]
    S3 --> S4["4. AddUserToOrganization<br/>relie agent ↔ organisation (verified ?)"]
    S4 --> S5["5. ChangeUserCurrentOrganization<br/>définit l'organisation courante"]
    S5 --> A["after — sauvegarde organisation + user"]
```

Trois objets distincts en sortent : **qui** est l'agent (User, via email), **où** il travaille
(Organization, via SIRET enrichi INSEE), et le **lien de confiance** entre les deux (`verified`
ou non, selon le FI).

À chaque connexion, `FindOrCreateUserThroughProConnect` resynchronise le nom (`usual_name`), le
prénom (`given_name`) et le téléphone (`phone_number`) de l’agent, **seulement quand le FI les
transmet** : une valeur vide ou absente laisse en place celle déjà connue du compte (certains FI
fédérés, comme celui de la CNAM, ne transmettent pas le téléphone). Le poste (`job_title`) n’est
jamais fourni par ProConnect et n’est donc pas touché. La chaîne MonComptePro applique la même
règle, poste compris.

Le controller appelle ensuite `sign_in`, qui crée la **session applicative DataPass**. La logique
de cycle de vie est isolée dans le concern `Authentication::SessionLifecycle` (durée, validation,
rotation). Au login, `rotate_session` régénère l'identifiant de session (protection
contre la *fixation de session*) tout en préservant l'`id_token` ProConnect (`omniauth.pc.id_token`) et le
chemin de retour. La session porte un unique plafond absolu : `expires_at` fixé à la connexion
(`SESSION_MAX_DURATION = 12.hours`) :

```ruby
rotate_session

session[:user_id] = {
  value: user.id,
  expires_at: SESSION_MAX_DURATION.from_now,
  max_duration: SESSION_MAX_DURATION.to_i,
  identity_federator:,
  identity_provider_uid:,
}
```

Enfin, si le FI a `choose_organization_on_sign_in?` à vrai (agent multi-organisations), DataPass
redirige vers la page de choix d'organisation (`user_organizations_path`). Sinon, direction le
dashboard.

## Connexions suivantes : ProConnect n'est plus sollicité

```mermaid
flowchart TD
    A["Requête de l'agent"] --> B["before_action :authenticate_user!<br/>(concern Authentication)"]
    B --> C{"session valide ?<br/>value + expires_at futur + max_duration = 12 h"}
    C -- Oui --> D["Accès autorisé<br/>(expires_at non modifié)"]
    C -- Non --> E["Redirige vers la connexion<br/>relance tout le flux ProConnect"]
```

Une fois connecté, DataPass vit sur **sa propre session** (cookie chiffré, plafond absolu de
12 h). À chaque requête authentifiée, `expires_at` est vérifié mais jamais prolongé : un seul
timer fixe depuis la connexion. Un ancien cookie sans marqueur `max_duration` valide (cookie
antérieur à DP-1820) est rejeté → reconnexion douce (re-clic silencieux si la session ProConnect
est encore active). DataPass ne
rappelle pas ProConnect à chaque page ; ProConnect ne sert qu'à prouver l'identité au moment du
login.

> **DP-1820** a simplifié le modèle introduit par DP-1789 : l'ancien mécanisme de fenêtre
> glissante (`slide_session_expiry`) et le plafond secondaire de 24 h (`SESSION_ABSOLUTE_TIMEOUT`,
> `absolute_expires_at`) sont supprimés. Il reste un seul timer absolu : `expires_at`.

Il y a donc **deux sessions distinctes** :

- les **tokens ProConnect** (`omniauth.pc.*`) — utilisés au login et conservés surtout pour la
  déconnexion globale ;
- la **session applicative DataPass** (`session[:user_id]`) — c'est elle qui maintient l'agent
  connecté (plafond absolu 12 h depuis la connexion, sans prolongation par l'activité).

## Mécanismes de sécurité

**Le `state` — éviter qu'une connexion soit détournée.**
Au moment d'envoyer l'agent vers ProConnect, DataPass génère un identifiant aléatoire propre à
cette tentative de connexion, le conserve dans la session et le transmet à ProConnect, qui le
renvoie inchangé. Au retour, DataPass vérifie que les deux correspondent (`valid_state?`). Sans
ce contrôle, un tiers pourrait forger une réponse d'authentification et la faire traiter par le
navigateur de la victime (attaque CSRF) ; le `state` garantit que la réponse traitée répond bien
à une demande émise depuis ce navigateur. En cas de différence, la connexion est rejetée.

**Le `nonce` — empêcher la réutilisation d'un ancien jeton.**
DataPass insère un second identifiant aléatoire dans la demande ; ProConnect le réinscrit à
l'intérieur de l'`id_token` qu'il délivre. DataPass vérifie ainsi que le jeton reçu a bien été
émis pour cette demande précise, et non rejoué à partir d'un échange antérieur intercepté. Là où
le `state` protège l'aller-retour de la requête, le `nonce` protège le contenu du jeton. Le
`nonce` n'est utilisable qu'une fois : il est retiré de la session dès sa vérification.

**La signature de l'`id_token` — fonder un droit sur un jeton authentique.**
La documentation ProConnect impose de vérifier la signature de l'`id_token` avant de lire ses
claims. La gem ne le fait pas : la sous-classe `OmniAuth::Strategies::DataPassProconnect`
(`lib/omniauth/strategies/data_pass_proconnect.rb`), déclarée à la place de la stratégie de la gem
sous le même nom `proconnect`, récupère les clés publiques de ProConnect (`jwks_uri`) à chaque retour et rejette tout jeton
non signé, signé par une autre clé, émis pour une autre application, par un autre émetteur ou
expiré. Avant novembre 2026 (DPP-202), l'`acr` de la double authentification était lu sans cette
vérification.

Un interrupteur permet de couper **la seule vérification de signature** sans redéployer, si
ProConnect venait à signer autrement (algorithme autre que RS256, clés JWKS indisponibles) et
bloquait ainsi toutes les connexions : le réglage `proconnect_id_token_signature_check`
(`Setting`, ou variable `PROCONNECT_ID_TOKEN_SIGNATURE_CHECK`), actif sauf s'il vaut `false`.
Coupé, l'`id_token` est décodé sans vérifier la signature, comme avant DPP-202, mais `iss`,
`aud`, `exp`, `nonce`, le `state` et la cohérence du `sub` restent contrôlés. C'est une
roue de secours : le remettre à `true` dès que la cause est corrigée.

**L'identité vérifiée et la double authentification obligatoires — pour tous les agents.**
(Octobre 2026, DPP-166 : double authentification pour tous ; décembre 2026, DPP-512 : `eidas0-mfa`
n'est plus accepté.) Dès la requête d'autorisation, DataPass réclame à ProConnect un niveau minimal
comme claim essentiel de l'`id_token` :
`claims={"id_token":{"acr":{"essential":true,"values":["eidas1-mfa","eidas2","eidas3"]}}}`
(`REQUIRED_ACR_VALUES`, `requested_claims`). Le niveau rendu est celui du plus faible de trois
critères : l'identité, l'authentification et le lien avec l'organisation. `eidas0-mfa` atteste d'un
second facteur, mais l'identité ou le lien avec l'organisation y est seulement déclaré.

Ce que ProConnect demande à l'agent dépend de son fournisseur d'identité :

- **ProConnect Identité** : le second facteur, puis FranceConnect si l'identité n'a pas été vérifiée
  depuis moins de 3 mois. Un compte existant n'est pas recréé : l'agent retrouve ses demandes. Si
  ProConnect Identité n'a pas pu vérifier son lien avec l'organisation (surtout de petites
  structures), `eidas1-mfa` est hors d'atteinte, même avec FranceConnect : la connexion est refusée.
- **Autre fournisseur avec double authentification** : la sienne, et le niveau qu'il déclare.
- **Autre fournisseur sans double authentification** : ProConnect envoie un code par email et rend
  `eidas1-mfa`, sans FranceConnect : l'identité repose sur l'annuaire de ce fournisseur. Ce relais
  s'arrête le 28/02/2027.

Au retour, comme l'exige la documentation ProConnect, DataPass vérifie l'`acr` de l'`id_token`
(`extra.acr`, `required_level_reached?`). S'il est insuffisant ou absent, la connexion est refusée
(`reject_sign_in_below_required_level`) : aucune session n'est ouverte, l'agent revient sur sa page
de départ ou de connexion avec la marche à suivre, et l'événement remonte dans Sentry en `error`.

En pratique, un refus arrive plutôt sous forme d'erreur (`access_denied` ou `invalid_request`, motif
`proconnect_refusal`). DataPass ne peut pas le distinguer d'un abandon : il affiche le même message,
qui n'affirme pas de cause (`proconnect_refusal?`). Les autres codes (`server_error`,
`temporarily_unavailable`…) gardent le message d'échec générique. Toutes ces erreurs remontent dans
Sentry en `warning`. La personne refusée revient sur sa page de départ (`return_to`, ou
`/verification-dirigeant` pour un dirigeant), sinon sur la page de connexion. Un agent qui ferme la page d'erreur
de ProConnect ne revient pas sur DataPass. Le relais par email n'existe pas pour les services sur le RIE.

Référence : https://partenaires.proconnect.gouv.fr/docs/fournisseur-service/double_authentification et
https://partenaires.proconnect.gouv.fr/docs/ressources/norme_eidas

> Repère : `acr` (*Authentication Context Class Reference*) = le niveau de garantie atteint ;
> les valeurs suffixées `-mfa`, `eidas2` et `eidas3` attestent d'un second facteur.

**La rotation de session — empêcher la fixation de session.**
Au moment du login (`sign_in`), DataPass régénère l'identifiant de session (`rotate_session` →
`reset_session`) pour qu'un identifiant éventuellement connu d'un attaquant avant authentification
ne donne aucun accès après. Les clés strictement nécessaires sont préservées : l'`id_token`
ProConnect (`omniauth.pc.id_token`, indispensable au logout global) et `return_to_after_sign_in`. Le plafond absolu de 12 h complète ce durcissement en
réduisant la fenêtre d'exploitation d'un cookie volé.

**Un compte refusé après ProConnect — en sortir.**
Quand ProConnect réussit mais que DataPass refuse le compte (`reject_failed_authentication` : adresse
e-mail différente de celle du compte portant le même `sub`, SIRET introuvable…), la session ProConnect
reste ouverte : un nouveau clic sur le bouton ramènerait le même compte, donc le même refus. Le message
propose donc « Se déconnecter de ProConnect » (`/auth/proconnect/logout`, avec l'`id_token` gardé en
session) pour choisir un autre compte. Si l'adresse e-mail de l'agent a changé, se déconnecter ne suffit
pas : le support doit mettre à jour le compte DataPass. Seul le motif voyage dans le flash
(`proconnect_account_refusal`), le texte est composé à l'affichage : la session tient dans un cookie de
4 Ko, déjà bien rempli par l'`id_token`.

**La durée de session courte — réduire la fenêtre d'exposition.**
L'ordre des contrôles dans `authenticate_user!` est volontaire : validité de session, puis
bannissement (`BannedUserError`), puis `return` — pour ne jamais autoriser l'accès d'un agent
banni. Limites de ce palier *stateless* (cookie store, sans store serveur) : pas de révocation à
distance ni de « déconnecter partout », un cookie volé reste valide jusqu'à son expiration (12 h).
Ces points seront traités par **DP-1790** (store serveur révocable).

## Vérification du statut de dirigeant (DPP-202)

ProConnect peut certifier qu'un usager est dirigeant d'une entreprise : il rapproche son identité
FranceConnect de la liste des dirigeants issue de Sirene et du RNE, pour le SIREN de
l'organisation choisie. La seule preuve renvoyée est l'`acr`
`https://proconnect.gouv.fr/assurance/certification-dirigeant`.

DataPass l'utilise par une **seconde stratégie OmniAuth**, `proconnect_dirigeant`
(`lib/omniauth/strategies/proconnect_dirigeant.rb`), lancée par un usager **déjà connecté** :

```mermaid
flowchart TD
    A["/verification-dirigeant (flag proconnect_dirigeant)"] --> B["POST /auth/proconnect_dirigeant<br/>siret_hint = SIRET de l'organisation courante<br/>claims : acr dirigeant essentiel + amr + sid"]
    B --> C["ProConnect"]
    C --> S["GET /auth/proconnect/callback<br/>state = celui de la certification dirigeant ?"]
    S -- oui --> D["GET /auth/proconnect_dirigeant/callback<br/>mêmes contrôles que la connexion<br/>(error=, state, signature, nonce)"]
    S -- non --> L["retour de connexion habituel<br/>(stratégie proconnect)"]
    D -- échec --> F["/auth/failure?strategy=proconnect_dirigeant<br/>→ page d'origine (return_to) ou /verification-dirigeant, avec le motif"]
    D --> E["DirigeantVerificationsController#create<br/>VerifyDirigeantThroughProConnect"]
    E --> G["compte ProConnect = usager connecté ?<br/>SIRET renvoyé ∈ SIREN de l'organisation ?<br/>acr = certification-dirigeant ?"]
    G --> H["Réussite : RecordProConnectDirigeantCertification date la certification<br/>Résultat en flash (attributs affichés seulement) → page d'origine (return_to) ou /verification-dirigeant"]
```

- **Pas de déconnexion ni de rotation de session** : le callback dédié n'ouvre pas de session.
  La route générique `auth/:provider/callback` est restreinte à `proconnect` et
  `mon_compte_pro`, pour qu'un retour dirigeant ne puisse jamais passer par `sessions#create`.
- **Session de connexion intacte** : la stratégie range `state` et `nonce` sous
  `omniauth.pc_dirigeant.*` et ne stocke pas ses jetons en session. L'`id_token` de la connexion,
  qui sert à la déconnexion, n'est pas écrasé. Elle n'a pas de chemin `/logout`.
- **Configuration** : la stratégie utilise l'application ProConnect de la connexion
  (`ProConnectConfig`), et annonce la même URL de retour, `<host>/auth/proconnect/callback`
  (`ProConnectConfig.redirect_uri`), la seule déclarée sur cette application (DPP-506).
- **Aiguillage du retour** : sur l'URL de retour de la connexion, `ProconnectDirigeant#other_phase`
  compare le `state` reçu à celui de la certification en session. S'ils sont égaux, elle redirige
  vers `/auth/proconnect_dirigeant/callback` avec les mêmes paramètres, sans échanger le `code` ;
  la stratégie y refait tous ses contrôles. Sinon, la connexion suit son cours. La stratégie est
  déclarée avant `proconnect` dans `config/initializers/omniauth.rb`, et doit le rester : la
  stratégie de connexion retire `omniauth.params` (donc `return_to`) de la session dès qu'elle
  traite un retour, et refuserait ce `state`. Une erreur que ProConnect renverrait sans `state` est
  traitée comme un échec de connexion.
- **Rapprochement du compte** : les deux parcours passant par la même application, le `sub`
  renvoyé est le même : `CheckProConnectDirigeantIdentity` le compare à `users.external_id`.
- **Limites connues** : ProConnect ne transmet pas la cause d'un refus (`error=invalid_request`
  même pour une organisation non couverte). La certification est enregistrée en base, sans durée
  de validité (voir « Démarrer un enregistrement au registre wallet »).

### Connexion par le bouton « ProConnect dirigeant »

ProConnect ne sait demander qu'un `acr` à la fois : soit le niveau de connexion, soit la
certification dirigeant. Le parcours dirigeant enchaîne donc deux cinématiques sans repasser par
une page DataPass :

```mermaid
flowchart TD
    A["POST /auth/proconnect<br/>parcours=dirigeant"] --> B["ProConnect : connexion eidas1-mfa ou plus"]
    B --> C["sessions#create<br/>niveau vérifié, ouverture de session"]
    C -- organisation classée publique --> R["return_to (ou /verification-dirigeant) : refus expliqué, personne connectée"]
    C --> D["302 GET /auth/proconnect_dirigeant?siret_hint=…<br/>autorisé une seule fois par le marqueur de session"]
    D --> E["ProConnect : certification dirigeant"]
    E --> S["GET /auth/proconnect/callback<br/>state de la certification : redirigé vers<br/>/auth/proconnect_dirigeant/callback"]
    S --> F["DirigeantVerificationsController#create"]
```

- Le paramètre `parcours=dirigeant` revient au callback par `env['omniauth.params']`.
- **Un seul passage par FranceConnect** : la connexion le demande, et la certification réutilise
  cette identité tant qu'elle a moins de 3 mois.
- **Limite connue (DPP-512)** : un dirigeant dont ProConnect Identité n'a pas vérifié le lien avec
  l'entreprise est refusé dès la connexion, alors que la certification aurait vérifié ce lien. On
  n'accepte pas `eidas0-mfa` pour ce seul parcours : `parcours=dirigeant` vient du navigateur, et
  n'importe qui pourrait l'ajouter pour contourner le niveau exigé.
- Le flag `proconnect_dirigeant` est ouvert partout sauf en production, où il s'ouvre avec le
  registre wallet : il suit le même Setting que le flag `registre_wallet`,
  `european_wallet_registry_open` (type `:enabled_if_true`, coupé par défaut, repli sur la variable
  `EUROPEAN_WALLET_REGISTRY_OPEN`). Un seul changement ouvre donc le registre aux agents publics
  et aux dirigeants. Il ne demande ni déploiement ni redémarrage :
  `Setting.set(:european_wallet_registry_open, 'true')`, et `Setting.unset` pour refermer.
- Le flag garde la page `/verification-dirigeant` et le retour réussi de ProConnect
  (`DirigeantVerificationsController`, 404 flag fermé), et les boutons qui mènent au parcours. La stratégie OmniAuth
  `proconnect_dirigeant` et la lecture de `parcours=dirigeant` ne le consultent pas : sans bouton,
  personne n'y arrive. Une requête forgée ne certifie rien : le retour réussi répond 404, et un échec
  renvoie, comme toujours, sur `return_to` ou sur `/verification-dirigeant`.
- Le départ d'OmniAuth n'accepte que le POST avec jeton CSRF (`omniauth-rails_csrf_protection`).
  Pour enchaîner par une redirection, `ProconnectDirigeant#request_call?` accepte aussi un GET, à
  condition que `sessions#create` ait posé le marqueur
  `omniauth.pc_dirigeant.chained_request` juste après la connexion. Le marqueur est l'heure de la
  connexion : il est consommé au premier usage et n'est plus accepté au-delà de deux minutes
  (`CHAINED_REQUEST_TTL`), pour qu'un lien externe suivi plus tard ne lance pas la certification
  sans POST. Un GET hors enchaînement tombe en 404.
- Si l'entreprise certifiée n'est pas celle de la connexion (`siret_outside_siren`), la page
  l'explique et propose de relancer la vérification. Pas de bascule automatique d'organisation.
- Le paramètre `return_to`, posé sur l'un ou l'autre formulaire de départ, suit la connexion,
  l'enchaînement et le retour de ProConnect (`env['omniauth.params']`). Après la certification,
  `DirigeantVerificationsController#create` y renvoie la personne, avec le résultat dans
  `flash[:dirigeant_verification]`. Un échec renvoyé par ProConnect (annulation, structure non
  certifiable) y ramène aussi : `OmniAuth::FailureReporter` recopie `return_to` dans
  `omniauth.origin`, que la `FailureEndpoint` transmet à `sessions#failure` (`origin`). Seul un
  chemin local est suivi (pas de `//`, de `\` ni d'hôte, `LocalReturnPath`) ; sinon, la personne
  arrive sur `/verification-dirigeant`.

### Secteur de l'organisation

La connexion ne contrôle pas le secteur : elle ne refuse personne et ne signale rien à Sentry.
Le secteur se contrôle au moment de l'action qui l'exige, dans sa policy.

- `PublicSectorClassification.new(organization)` lit le payload INSEE déjà en base, sans appel
  externe. Il répond `public_sector?` et `known?` ; une organisation du secteur privé est connue
  sans être publique. Sans catégorie juridique, le secteur est inconnu : ni public, ni privé.
  `public_sector?` s'écrit comme la règle : secteur connu, SIREN absent des
  `never_public_sirens`, unité légale active, et SIREN présent dans les `always_public_sirens` ou
  catégorie juridique publique.
- La règle est celle de ProConnect (`computeServicePublicInfo` du paquet
  `@proconnect-gouv/proconnect.identite`) et de l'Annuaire des Entreprises, avec les listes
  recopiées dans `config/public_sector_classification.yml` (78 catégories juridiques, SIREN
  toujours publics et SIREN jamais publics, commit source indiqué dans le fichier). Les listes
  blanche et noire de ProConnect y deviennent `always_public_sirens` et `never_public_sirens`,
  nommées par leur effet. La liste des SIREN toujours publics écarte une ligne du
  Grist mal saisie (`77566343803654.0`, un SIRET passé en nombre), qu'aucun SIREN ne peut faire
  correspondre, ni chez ProConnect ni chez nous.
- Pas d'exception pour le RIE : ProConnect y accorde le rôle `agent_public` d'office, mais ce
  rôle n'est pas exploitable par les fournisseurs de service. La règle s'applique donc partout.
- Une policy ne refuse que sur une information connue et contraire. `OrganizationPolicy#start_dirigeant_verification?`
  refuse la certification dirigeant à une organisation classée publique, et la laisse passer
  quand le secteur est inconnu. La page `/verification-dirigeant` explique alors le refus
  (`organization_is_public_service`) sans proposer le bouton. La connexion par le parcours
  dirigeant ne lance pas l'aller-retour ProConnect : elle ramène la personne, toujours connectée,
  sur son `return_to` s'il y en a un (la page de démarrage du registre, qui explique le refus),
  sinon sur `/verification-dirigeant`. Le retour de ProConnect est refusé de la même façon. C'est la soumission (DPP-211) qui exigera un
  secteur connu.
- À la connexion, les données INSEE ne sont pas attendues : `UpdateOrganizationINSEEPayload`
  met en file leur rafraîchissement quand elles manquent ou datent de plus de 24 heures. Tant
  qu'aucun appel n'a abouti, `known?` reste faux.
- Le statut de dirigeant ne se déduit ni du paramètre `parcours` (libre, posé par le formulaire
  de départ) ni de la connexion : une entreprise privée qui choisit `parcours=dirigeant` est
  connectée avant la certification, et le reste si elle l'abandonne ou si elle échoue. Chaque
  action qui suppose le statut vérifie elle-même une certification réussie et encore valide
  (DPP-206 pour le registre). DPP-202 n'expose aucune action de ce type, seulement l'affichage du
  résultat.

## Démarrer un enregistrement au registre wallet (DPP-206)

Le formulaire `registre-wallet` ne s'ouvre qu'à deux profils, plus le cas d'attente du secteur. `AuthorizationRequestCreationRules`
reconnaît la définition par `AuthorizationDefinition#wallet_registry?` et applique ses règles au
démarrage (`new?` et `create?`, donc adresse directe comprise) :

| Profil | Condition (`WalletRegistry::Eligibility`) | Phrase de l'introduction |
|---|---|---|
| agent public | `PublicSectorClassification#public_sector?`, rattachement non `manual` | aucune (rien à prouver, retour de recette d'Eva du 2026-12-03) |
| dirigeant | `dirigeant_verified_at` renseigné sur le rattachement de l'utilisateur à cette organisation | « ProConnect l'a vérifié à votre connexion » |
| secteur en attente | catégorie juridique encore inconnue (données INSEE pas encore lues), rattachement non `manual` | « Nous n'avons pas encore pu lire la catégorie juridique de votre organisation… » ; le secteur sera contrôlé à la soumission (DPP-211) |

- **Rattachement déclaratif** : un rattachement que l'utilisateur a créé lui-même
  (`organizations_users.manual`, via `User::OrganizationsController#create`) ne donne pas la qualité
  d'agent public, ni le démarrage en attendant le secteur : refus `:self_declared_organization_link`.
  `verified` ne sert pas de critère : avec la plupart des fournisseurs d'identité d'administration,
  même le rattachement créé à la connexion est `verified: false`. Une entreprise rattachée à la main
  garde le refus habituel, la certification dirigeant vérifiant elle-même le SIRET.

- **Dirigeant certifié ailleurs** : une personne certifiée pour une autre organisation que celle de
  sa connexion reçoit `:executive_certified_for_another_organization`, qui nomme l'entreprise
  certifiée (`WalletRegistry::Eligibility#certified_organization`) et propose la certification de
  l'organisation courante, au lieu du refus prévu pour un agent.

- **Réponse contredite (RG10)** : un agent public qui a répondu « Le dirigeant d'une entreprise »
  (`parcours=dirigeant`) reste sur la page de démarrage avec « … avec ce choix », sans bouton
  ProConnect, et change de réponse (`WalletRegistry::Eligibility#contradicted_by?`, vérifié par
  `AuthorizationRequestsController#new`). La réponse n'est pas gardée en session : l'introduction
  ouverte par son adresse reste accessible à un agent public.

- **Certification retenue** : à la réussite, `RecordProConnectDirigeantCertification` (dernière
  étape de `VerifyDirigeantThroughProConnect`) date la certification sur le rattachement
  `organizations_users` de l'utilisateur à son organisation courante (`dirigeant_verified_at`).
  C'est la date de la dernière vérification réussie : elle survit à la déconnexion et ne vaut que
  pour cette organisation. Sa présence suffit pour démarrer, sans durée de validité : la
  certification sera refaite à chaque soumission (DPP-211).
- **Preuve conservée** : la même étape écrit aussi une ligne `WalletRegistry::ExecutiveCertification`
  par session ProConnect qui certifie le dirigeant (utilisateur, organisation, SIREN, SIRET, `sub`, `acr`, `amr`, `sid`,
  `idp_id`, `auth_time`, `certified_at`). Elle ne dépend pas du rattachement
  `organizations_users`, qui peut disparaître, et l'événement `executive_certification` du journal
  d'une demande pointe vers elle. Voir [Journal des événements et conservation](./journal_des_evenements.md).
- **Révocation** : seul un retour négatif de ProConnect (`acr_not_dirigeant`, ou pas d'`acr`) vide
  la colonne, dans `CheckProConnectDirigeantACR`. L'organizer ne lit l'`acr` qu'après avoir vérifié
  le compte ProConnect et le SIRET : une réponse sur un autre compte ou une autre entreprise ne
  révoque rien. Les autres échecs (interruption ou erreur
  ProConnect, compte ProConnect différent, SIRET hors SIREN, organisation sans SIREN, session
  ProConnect absente) ne disent rien du statut de dirigeant et la laissent intacte.
- **Lecture** : `WalletRegistry::Eligibility` lit le rattachement (scope
  `OrganizationsUser.certified_dirigeant`) ; toutes les policies qui passent par
  `AuthorizationRequestCreationRules` donnent donc la même réponse.
- **Arbre d'éligibilité** : déconnecté, `/formulaires/registre-wallet/demande/nouveau` renvoie,
  comme pour tout formulaire, à la page de la définition (`/demandes/registre-wallet/nouveau`), qui
  montre l'arbre (règle `registre_wallet` de
  `db/data/eligibility_rules.yml`). Il demande « Êtes-vous : » : « Le dirigeant d'une entreprise »
  et « Un agent d'une administration ou d'une collectivité » mènent, par « Commencer
  l'enregistrement », à la page de démarrage avec `parcours=dirigeant` ou `parcours=agent` ; « Une
  association » n'a pas de bouton et renvoie au support. `parcours` (liste blanche
  `Organisms::WalletRegistry::SignInComponent::ANSWERS`) ne sert qu'à l'affichage : l'éligibilité est tranchée après la
  connexion. Connecté, « Changer de réponse » rouvre l'arbre (`changer_de_reponse=true`).
- **Page de démarrage** : la page habituelle de DataPass
  (`authorization_requests/unauthenticated_start`), servie par la page de la définition, seule porte
  d'entrée d'une demande : arbre, connexion, refus, puis introduction. Un refus y passe par
  `authorization_requests/refusals/registre_wallet`, qui rend la même page avec le message. Sous le titre, tout le bloc de démarrage
  (sous-titre, frise des étapes, connexion) passe par `render_custom_start_or_default` : un partial
  `authorization_requests/unauthenticated_start/<id de la définition>/_start` le remplace s'il
  existe, sinon la page garde `_default_start`, celui de tous les formulaires. Celui du registre
  (`registre_wallet/_start`) reprend les textes du prototype (« Votre enregistrement va se dérouler
  en 4 étapes », « 5 jours ouvrés », « Pour enregistrer votre organisation »), puis affiche le
  message du refus, le rappel de la réponse et un seul bouton « S'identifier avec ProConnect »
  (composant `Organisms::WalletRegistry::SignInComponent`). Pour `parcours=dirigeant`, si
  `proconnect_dirigeant` est actif, ce bouton ouvre le parcours dirigeant : déconnecté, il poste
  `parcours=dirigeant` vers `/auth/proconnect` (champ lu par `ProConnectDirigeantJourney` dans
  `omniauth.params`) ; connecté, il poste vers `/auth/proconnect_dirigeant` avec le SIRET. Le
  retour après la connexion ou la certification (`return_to`) vise la page de la définition, avec
  `parcours` : un échec de la vérification y revient avec son motif dans le flash. Une personne déjà
  connectée qui ne remplit pas les conditions reste sur la page, avec le refus. L'entrée n'appelle
  pas l'INSEE : un secteur encore inconnu (`PublicSectorClassification#known?` faux) laisse entrer
  (`:sector_pending`), le contrôle se fera à la soumission.
- **Ouverture** : flag `registre_wallet`, ouvert hors production, et en production quand le
  `Setting` `european_wallet_registry_open` vaut `true` (le même réglage ouvre les pages publiques
  du wallet ; voir [Paramétrage en base](parametrage_en_base.md)). Les décisions du vérificateur
  (inscription, et rejet quand il existera) ont leur propre réglage, `wallet_registry_verifier_decisions_open`,
  coupé par défaut partout : ouvrir le registre ne les ouvre pas.
- **Soumission** (DPP-211) : `WalletRegistry::Eligibility` peut être rappelé pour revérifier que la
  personne est toujours dirigeante. Les étapes d'un brouillon déjà commencé ne sont pas bloquées.

## Validation partagée avec Rails Pulse

Le tableau de bord Rails Pulse (`/rails_pulse`) est réservé aux admins. Pour vérifier la
session, il réutilise le même prédicat que l'app : `Authentication::SessionLifecycle.valid_session?`
(voir `config/initializers/rails_pulse.rb`). Une seule logique de validation, pas de doublon.

## Déconnexion

```mermaid
flowchart TD
    A["GET /compte/deconnexion (sessions#destroy)"] --> B["sign_out<br/>supprime session[:user_id] (déconnexion DataPass)"]
    B --> C["Redirige vers /auth/proconnect/logout"]
    C --> D["end_session_endpoint ProConnect (id_token_hint)<br/>déconnexion globale côté ProConnect"]
```

L'`id_token_hint` est l'`id_token` gardé en session à la connexion. Il n'y est écrit qu'une fois
tous les contrôles du retour passés : un retour refusé laisse intact le jeton de la personne déjà
connectée. La stratégie dirigeant n'écrit jamais cette clé.

## Provider legacy MonComptePro

Un second provider existe dans `config/initializers/omniauth.rb` : `mon_compte_pro` (l'ancêtre,
AgentConnect/MonComptePro, aujourd'hui ProConnect Identité interrogé en direct, hors fédération
ProConnect). Il ne sert plus à se connecter : il ne reste que pour changer d'organisation avec
le prompt `select_organization`, que la fédération ProConnect ne propose pas encore. Les boutons
« Rejoindre une autre organisation » (`user/organizations/index`, agents ProConnect Identité) et
« Changer d'organisation » (`authorization_requests/closed_organization`) l'utilisent.

Comme ce provider ne passe pas par la double authentification ProConnect, son callback n'ouvre
jamais de session. `SessionsController#create_from_mon_compte_pro` exige :

- un agent déjà connecté, via ProConnect (`identity_federator` de la session à `proconnect`) ;
- le même email côté MonComptePro que celui de l'agent connecté.

Si c'est le cas, `ChangeCurrentOrganizationThroughMonComptePro` change l'organisation courante
(lien vérifié, « from MonComptePro identity ») et la session ProConnect est conservée. Sinon :
message d'erreur, `Sentry.capture_message` en `warning`, redirection vers l'accueil.

`AuthenticateUserThroughMonComptePro` et `FindOrCreateUserThroughMonComptePro` n'ont plus
d'appelant ; leur retrait, avec celui du provider, attend que ProConnect propose le choix
d'organisation.

## En une phrase

ProConnect prouve l'identité une fois (OIDC code flow) ; DataPass en tire trois objets — agent,
organisation, lien de confiance — puis vit sur sa propre session courte (plafond absolu 12 h
depuis la connexion, sans prolongation par l'activité).

## Fichiers de référence

| Rôle | Fichier |
|---|---|
| Config des providers, scopes | `config/initializers/omniauth.rb` |
| Contrôles du retour ProConnect, niveau `acr` demandé | `lib/omniauth/strategies/data_pass_proconnect.rb` |
| Signalement des échecs OmniAuth | `lib/omniauth/failure_reporter.rb` |
| Stratégie de vérification du dirigeant | `lib/omniauth/strategies/proconnect_dirigeant.rb` |
| Contrôles du statut de dirigeant | `app/organizers/verify_dirigeant_through_pro_connect.rb` |
| Page de vérification du dirigeant | `app/controllers/dirigeant_verifications_controller.rb` |
| Secteur d'une organisation | `app/services/public_sector_classification.rb` (règle) |
| Listes du secteur public | `app/services/public_sector_lists.rb` + `config/public_sector_classification.yml` |
| Refus de la certification dirigeant au secteur public | `app/policies/organization_policy.rb` (`start_dirigeant_verification?`) |
| Gem du flux OIDC ProConnect | `omniauth-proconnect` (`lib/omniauth/proconnect.rb`) |
| Routes auth | `config/routes.rb` (`auth/:provider/callback`, `compte/deconnexion`) |
| Bouton de connexion | `app/views/pages/shared/unauthenticated_pages/_pro_connect.html.erb` |
| Aiguillage du callback, niveau `acr` exigé, logout | `app/controllers/sessions_controller.rb` |
| Session applicative (sign_in/out) | `app/controllers/concerns/authentication.rb` |
| Cycle de vie de session (durée, validation, rotation) | `app/controllers/concerns/authentication/session_lifecycle.rb` |
| Organizer ProConnect | `app/organizers/authenticate_user_through_pro_connect.rb` |
| Organisation depuis le SIRET | `app/interactors/find_or_create_organization_through_pro_connect.rb` |
| Enrichissement INSEE | `app/interactors/update_organization_insee_payload.rb` |
| User depuis l'email | `app/interactors/find_or_create_user_through_pro_connect.rb` |
| Lien agent ↔ organisation | `app/interactors/add_user_to_organization.rb` |
| Organisation courante | `app/interactors/change_user_current_organization.rb` |
| Caractéristiques d'un FI | `app/models/identity_provider.rb` + `config/identity_providers.yml` |
| Provider legacy (changement d'organisation) | `app/organizers/change_current_organization_through_mon_compte_pro.rb` |
| Parcours dirigeant (enchaînement, retours) | `app/controllers/concerns/pro_connect_dirigeant_journey.rb` |
| Certification retenue sur le rattachement | `app/interactors/record_pro_connect_dirigeant_certification.rb` |
| Entrée du registre wallet | `app/models/wallet_registry/eligibility.rb`, `app/components/organisms/wallet_registry/sign_in_component.rb`, `app/views/authorization_requests/unauthenticated_start/registre_wallet/_start.html.erb` |

## Glossaire

| Terme | En clair |
|---|---|
| **ProConnect** | Le service de l'État qui authentifie les agents publics pour le compte de nombreuses applications. DataPass lui délègue entièrement la connexion. |
| **Fournisseur d'identité (FI)** | Le service qui détient et vérifie réellement l'identité de l'agent (annuaire d'un ministère, ProConnect-Identité…). ProConnect choisit le bon selon l'email de l'agent. |
| **OIDC (OpenID Connect)** | Le protocole standard d'authentification déléguée utilisé entre DataPass et ProConnect pour échanger une preuve d'identité de façon sécurisée. |
| **Fédérateur d'identité** | Un intermédiaire qui regroupe plusieurs fournisseurs d'identité derrière une seule porte d'entrée. ProConnect en est un. |
| **Token (jeton)** | Une donnée signée délivrée par ProConnect qui atteste que l'agent a été authentifié et permet à DataPass de récupérer ses informations. |
| **Scope** | La liste des informations que DataPass a le droit de demander sur l'agent (nom, email, SIRET…). |
| **SIRET** | Le numéro qui identifie officiellement l'organisation (l'employeur) de l'agent. DataPass s'en sert pour reconnaître l'organisation. |
| **INSEE Sirene** | Le registre officiel des entreprises et administrations. DataPass y récupère les informations détaillées d'une organisation à partir de son SIRET. |
| **Session** | L'état de connexion maintenu par DataPass après authentification (plafond absolu 12 h depuis la connexion, sans prolongation), qui évite de repasser par ProConnect à chaque page. |
| **MFA (double authentification)** | Une vérification supplémentaire (code sur téléphone, application, code reçu par email…) en plus du mot de passe. DataPass l'exige pour tous les agents qui se connectent via ProConnect. |
| **Back-channel** | Un échange direct de serveur à serveur entre DataPass et ProConnect, sans passer par le navigateur de l'agent — donc non exposé côté client. |
| **state / nonce** | Deux identifiants aléatoires générés par DataPass pour s'assurer que la réponse reçue de ProConnect est authentique et n'est pas rejouée. |
