# Dragon Stream 0.7.0-alpha02

**Statut : développement de la 0.7.0.** La [publication signée 0.6.0-alpha01](https://github.com/floxiby/DragonTV/actions/runs/53043780349) a réussi. Le lot 0.7.0 reprend les intégrations reportées, sur la base des contrats utilisateur des plugins serveur, sans reproduire leurs pages Web. Les essais TV de la 0.6.0 et de la 0.7.0 restent à confirmer.

Application Android TV / Google TV dérivée de Wholphin. Base : [Wholphin v1.1.2](https://github.com/damontecres/Wholphin/tree/v1.1.2), commit `c530f5c5f6092880fb21ab29b4f300a74aa66b3b`. Licence GPL-2.0 : voir LICENSE et le dépôt source amont. Les noms, crédits et licences amont sont conservés dans le code. L'application a un identifiant indépendant (`fr.dragon.tv.debug` en debug, `fr.dragon.tv` en release).

## Correctifs 0.7.0-alpha02

- Retour TV : le menu contextuel pouvait grandir après sa première composition et indexer la liste de focus initiale hors limites. Les emplacements de focus suivent désormais la taille courante et les actions optionnelles sont ajoutées après les actions natives. Crash exact à confirmer sur le téléviseur.
- Rapport de crash Dragon Stream traduit en français/anglais, anciens libellés de marque corrigés dans 25 autres langues, contrôle automatique de l’ensemble des sources assemblées. Les identifiants techniques et crédits Wholphin restent inchangés. Les rapports volontaires ne contiennent plus les préférences partagées ni le logcat.
- Watch Finder devient « Que regarder ? » ; boutons de modes défilables à la télécommande. Media Support devient « Demandes et signalements » : onglets Votes et Signalements, conservation du suivi et des votes, création de demandes depuis Jellyfin Web uniquement. Les APIs de recherche et création restent testées mais ne sont pas accessibles en TV. Largeur bornée lorsque le menu latéral est ouvert, titres longs tronqués sur deux lignes, pluralisation des votes.
- Tests ajoutés : croissance/réduction des emplacements de focus, menu Compose avec actions asynchrones, bouton de vote en largeur réduite. Publication DEV conditionnée à la réussite des tests et à la vérification du certificat permanent.
- CI : première validation alpha02, compilation réussie, 76 tests réussis sur 77 comptabilisés ; échec d'initialisation Robolectric lors de la récupération Maven du SDK simulé. SDK 34 et SDK de compilation 37 instrumentés, versions exactes de Robolectric 4.17, désormais résolus par Gradle avant exécution hors ligne. Les tests Compose restent obligatoires ; aucune désactivation. Deuxième validation : SDK résolus et 76 tests réussis, deux tests d'interface échoués à l'activation par clic tactile des composants TV. Les tests utilisent désormais la prise de focus explicite, l'assertion de focus et l'appui sur la touche centrale de la télécommande, comme les tests amont ; les assertions de callback et de mise en page restent obligatoires. L'identifiant historique de préférences serveur Wholphin est conservé pour ne pas perdre les réglages existants.

## Nouveautés 0.7.0-alpha01 (historique)

- Media Support : page native de demandes et votes (liste et filtre personnel, catégories et recherche films/séries fournies par le serveur, confirmation explicite, doublons et contenus déjà disponibles), signalements généraux et liés à un média depuis le menu contextuel, suivi de ses signalements. Contrat versionné /MediaSupport/integration/v1 et routes utilisateur /ContentRequests et /MediaSupport/issues. Les demandes de langues avancées restent dans Media Support Web.
- Hover Preview : recherche des bandes-annonces uniquement à l'ouverture du menu contextuel d'un film, d'une série ou d'un épisode. Lecture locale dans le lecteur existant, ou ouverture explicite de l'application externe pour YouTube, Dailymotion, Vimeo (URL canonique vérifiée, sans jeton Jellyfin). Aucun autoplay au focus, aucune WebView, aucun appel administrateur. Les badges techniques et la disposition de fiche seront traités dans le lot interface.
- Watching Wrapped : affiche le bilan personnel disponible et publié selon le statut du serveur, durée de visionnage, compteurs et préférences, sans recalcul local. Vérifie le profil, la période et le caractère non-preview ; exclut les données collectives et les routes administrateur. Contrat 0.1.12 vérifié dans les sources, 0.1.13 à confirmer sur le serveur. Les histoires animées, thèmes et images de récapitulatif restent côté Web.
- Watch Finder 1.1.2 : les noms d’affichage Bonfire proviennent du serveur ; la réponse des thèmes vide peut contenir plus de 80 éléments, le client en affiche au plus 80. Résultats de recherche invalidés lorsqu’on modifie la requête.
- Studio Collections 2.0 : les routes d’accueil, groupes et médias utilisées par l’intégration existante sont conservées ; Collection Shuffle reste via HSS, Avatar Sync reste transparent via Bonfire et Jellyfin. Watch Control 1.0 reste inchangé.
- Collection Completer 0.8.1 : l’API de gestion requiert RequiresElevation ; pas d’accès TV à l’administration. La recherche Media Support permet déjà les demandes de titres à venir. Server Branding : aucune route publique de ressources native confirmée dans les sources consultées, conservation de l'identité Dragon Stream en attendant un contrat public dédié. Library Quality : aucun écran.
- Détection optionnelle et indépendante après authentification, session et token vérifiés aux deux extrémités, requêtes annulables, aucun changement de package Android ni de signature. Paramètres reste dernier. Tests HTTP des nouveaux contrats, accès refusé, doublons, votes, URLs externes, profils et période Wrapped, catalogue de thèmes étendu.

## Nouveautés 0.6.0-alpha01

- Accueil : HSS chargé sans attendre le calcul de l'accueil de secours. Les rangées HSS et natives apparaissent dès qu'elles sont prêtes, avec quatre requêtes de rangées simultanées maximum ; leur ordre initial reste stable. Les sections lentes ne bloquent plus toutes les autres. Repli natif conservé.
- Robustesse : délais bornés sur les requêtes de l'accueil, annulation au changement de session, messages localisés et nouvelle tentative. Les rangées déjà disponibles restent accessibles pendant un rafraîchissement HSS ou une erreur globale.
- Télécommande : focus initial sur une rangée disponible, puis conservation du focus lors de l'arrivée des autres rangées. Arrière-plan demandé après 180 ms de focus stable ; palette calculée sur une miniature, sans changer l'image visible.
- Personnalisation : éditeur du menu existant par profil, réorganisation et épinglage des bibliothèques et des entrées admissibles, accès via Plus, bouton Tout épingler, application ou annulation explicites. Les entrées fixes et les raccourcis des plugins conservent leur emplacement. Pas de nouvel éditeur HSS : le serveur reste la source de l'ordre et du contenu de ces sections.
- Diagnostic : mesure de la durée jusqu'à la première rangée disponible en plus du chargement total. Calcul de la taille et vidage du cache d'images déportés hors du thread UI.
- Tests automatiques de progression réelle sur HTTP, limitation de concurrence, annulation, ordre, focus, filtres Watch Control et personnalisation. Le pipeline valide aussi les tests antérieurs avant publication. Aucun résultat de performance sur téléviseur n'est revendiqué avant validation réelle.

## Nouveautés 0.4.0-alpha01

- Retour TV : Paramètres devient le dernier élément de la liste défilante, après les bibliothèques et les éléments « Plus ». Profil, Accueil et Recherche restent fixes ; les bibliothèques disposent d'une ligne visible supplémentaire.
- Démarrage : le sélecteur Bonfire authentifié ne dépend plus de la liste publique Jellyfin, de la version serveur ou de Quick Connect. Les comptes publics sont chargés pour un serveur sans Bonfire, lorsqu'aucun compte Bonfire valide n'est enregistré ou lorsqu'on choisit un autre compte. La détection Bonfire, les PIN et la validation de la nouvelle identité restent obligatoires ; les erreurs de détection ne permettent pas un contournement.
- Versions serveur : le contrôle informatif s'exécute après l'affichage du sélecteur ; Quick Connect est vérifié lorsqu'il est utile. Contrôle automatique des mises à jour après la sélection du profil et annulation à la sortie de l'activité. Suppression du préchauffage redondant des codecs au démarrage (initialisation déjà paresseuse dans le service de lecture). Aucun changement du moteur de lecture.
- Diagnostic local : mesure du chargement complet du sélecteur, en plus des étapes de démarrage et profil déjà disponibles. Les gains effectifs restent à mesurer sur le téléviseur ; aucun temps chiffré n'est promis.
- Tests de contrat de chargement, cas avec/sans Bonfire, session expirée et erreurs, vérification de l'ordre des entrées du menu. Les tests précédents sont conservés. Les tests de démarrage amont sont adaptés à la signature du constructeur et vérifient que le profil est toujours verrouillé avant d'afficher le sélecteur. Le premier build 0.4.0 a compilé le code principal mais échoué à la compilation de l'ancien test ; le test a été corrigé. Au deuxième passage, 48 tests sur 50 ont réussi ; les deux tests d'analyse de version utilisaient encore 0.3.0-alpha01 comme valeur attendue. Ils comparent maintenant la version Android réellement compilée à sa représentation normalisée, et vérifient la transition historique alpha/stable indépendamment. Le workflow continue de vérifier le numéro exact de l'APK.
- Watch Control : menu Médias masqués, recherche et restauration ; appui long sur un film, une série, une saison ou un épisode pour accéder aux actions de masquage, de restauration et aux statistiques. Retrait de Continuer à regarder et À suivre via les scopes dédiés, avec une confirmation et sans effacement de la position de lecture. Les filtres serveur s’appliquent aux listes natives ; les rangées HSS sont filtrées en complément (meilleur effort avec délai borné ; les rangées combinées distinguent la reprise et À suivre par la position de lecture).
- Watch Finder : menu dédié, tirage au sort film/série non vu ou toute collection, recommandations de groupe, choix des participants, genres, affinités (une référence par participant), recherche de thèmes, résultats ouvrant les fiches natives. Les résultats, droits, bibliothèques communes et métadonnées sont déterminés par le serveur. Les affinités et thèmes nécessitent la version 1.1.1 et un index exploitable ; les problèmes de références côté serveur ne sont pas corrigés par le client Android.
- Contrats vérifiés dans les sources des plugins : routes /WatchControl et /MovieNight (nom historique de Watch Finder). Détection indépendante après sélection du profil, menus facultatifs, jeton du profil actif, annulation et contrôle de session, redirections HTTP désactivées. Aucun endpoint administrateur appelé. Les serveurs sans ces plugins conservent leurs fonctions natives.
- Tests ajoutés : 12 tests de contrat et HTTP (identité du profil, scopes, payloads, filtres HSS, recommandations, absence, redirections, navigation). La navigation à la télécommande et les performances réelles restent à valider sur TV.

## Nouveautés 0.3.0-alpha01

- Nouveau nom visible : Dragon Stream (DEV pour le canal de développement), sans modification de l'identifiant Android, du certificat, du dossier de données, du dépôt GitHub ni des noms techniques des assets GitHub. Les installations Dragon TV existantes continueront à recevoir les mises à jour.
- Thème par défaut bleu nuit, violet et bleu clair. La valeur de préférence historique PURPLE est conservée ; les autres thèmes et réglages par profil sont inchangés.
- Menu latéral : profil, accueil, recherche et paramètres toujours visibles ; seules les bibliothèques défilent. Contraste renforcé et navigation par clés stables. La liste des bibliothèques est filtrée par couple serveur/profil et ne conserve pas les entrées d'un autre profil.
- Sélection des profils Bonfire : cartes régulières, focus lisible, avatar centré, indication du profil actif et du PIN. Le choix du profil, le PIN, la connexion et les routes Jellyfin ne changent pas.
- Les fonctionnalités HSS, Studio Collections et de lecture validées restent inchangées.
- Tests de navigation, isolation des profils, contraste des couleurs, compatibilité du système de mise à jour et régressions antérieures. Le workflow dev/0.3.0 compile sans clé permanente et ne publie aucun APK ; publication sur main seulement après intégration et approbation des logos, matérialisée par branding/FINALIZED.md.
- Identité visuelle définitive : icône Android, icône ronde, bannière Android TV 16:9, logo du sélecteur de profils et écran de chargement fourni. Aucun temps d'attente imposé pour afficher l'écran de démarrage. Les images du dossier `branding/android-res` sont vérifiées par empreinte SHA-256 et intégrées par `scripts/apply.sh`. Le visuel de bannière fourni est conservé sans texte ajouté ; cela reste à adapter si une distribution officielle Android TV est envisagée.
- Les [tests du lot 0.3.0 avant intégration des logos](https://github.com/floxiby/DragonTV/actions/runs/52961012305) sont réussis. La CI finale vérifie aussi les dimensions et références des ressources d'identité ; la [CI finale](https://github.com/floxiby/DragonTV/actions/runs/52971901321) est réussie et la version a été validée sur TV.

## Nouveautés 0.2.0-alpha02

- Studio Collections : logos centrés, mise à l'échelle proportionnelle (sans étirement ni recadrage), marges intérieures des cartes. Les autres cartes de studio gardent leur rendu natif.
- Libellés français : « Télécharger et mettre à jour », « Rechercher et télécharger », « Combiner Continuer à regarder et À suivre ». Correction des entités HTML affichées littéralement.
- Test de régression de la mise à l'échelle des logos au format panoramique, vertical, carré et paysage ; contrôle XML des trois libellés avant compilation.
- La 0.2.0-alpha01 a été compilée, signée et publiée après [succès des tests](https://github.com/floxiby/DragonTV/actions/runs/52940808395). La synchronisation HSS fonctionne sur la télévision du testeur. La 0.2.0-alpha02 a été testée et validée sur sa télévision le 31 décembre 2026.

## Nouveautés 0.2.0-alpha01

- Synchronisation de l'accueil natif avec [Home Screen Sections 3.0.4.0](https://github.com/IAmParadox27/jellyfin-plugin-home-sections/tree/3.0.4.0) : titres, ordre, formats des cartes, affichage des titres, menu de détails et préférence d'activation du profil. Requêtes en lecture seule sous l'identité et le jeton du profil Jellyfin actif.
- Les sections renvoyant des médias Jellyfin (dont Collection Shuffle) s'affichent sans traitement spécifique. Studio Collections : traitement natif des groupes configurés, ordre, logos locaux/prédéfinis ou HTTPS, groupes vides et compteurs selon les réglages du serveur ; navigation par studios et droits du profil actif. Compteur combiné films et séries. Pas de vidéo au survol ni de reproduction des pages JavaScript.
- Repli sur l'accueil Jellyfin natif si le plugin est absent, désactivé, indisponible ou ne fournit aucune section exploitable. Les sections web uniquement ou en erreur sont omises si d'autres sections fonctionnent.
- Chargement parallèle borné, 80 sections maximum, limite locale de médias par rangée (maximum 100), délais maximaux et annulation au changement de profil. Les sections HSS n'ont pas de bouton « Voir plus » générique ; le cache serveur HSS reste géré par le plugin.
- Diagnostic local : source et état de l'accueil. Les réglages locaux restent disponibles pour le mode de secours. Les pages Discover, Upcoming et MyRequests ne sont pas couvertes par ce lot.
- Mise à jour depuis la 0.1.1-alpha01 signée avec le même certificat, sans désinstallation et sans perte intentionnelle des réglages.
- Tests HTTP du contrat HSS, de l'ordre des sections, du repli, du profil actif, des groupes Studio Collections et des erreurs partielles.

## Nouveautés 0.1.1-alpha01

- Signature permanente des APK DEV via une clé PKCS#12 privée générée sur le PC du propriétaire et placée uniquement dans les secrets GitHub Actions. La CI vérifie son certificat public avant publication. Sans cette clé, elle valide le code et compile mais ne distribue pas l'APK temporaire.
- L'identifiant Android reste `fr.dragon.tv.debug`. Une dernière désinstallation de l'ancienne alpha03 est nécessaire si le certificat diffère ; ensuite, les mises à jour signées avec la même clé conservent les réglages.
- Mise à jour intégrée depuis Paramètres > À propos > Rechercher des mises à jour. Canal DEV GitHub fixe, limité aux préversions Dragon TV signées. Contrôles de taille, empreinte SHA-256, certificat installé, identité du package et version croissante avant la confirmation Android. Aucune installation silencieuse. Autorisation d'installer des applications à accorder une seule fois.
- Diagnostic local dans Paramètres > À propos > Diagnostic : version, mémoire utilisée, temps d'initialisation, chargement des profils, changement de profil, chargement de l'accueil et recherche de mise à jour. Mesures de la session en cours, sans données personnelles et sans télémétrie.
- Tests automatiques de sélection de version et de rejet des mises à jour invalides. Aucun changement de HSS dans ce lot.

## Configurer la signature définitive (une seule fois)

Depuis le PC Windows du propriétaire, installer GitHub CLI et Java 21 (JDK). Exécuter le script [scripts/setup-signing.ps1](scripts/setup-signing.ps1) après lecture. La clé `%LOCALAPPDATA%\DragonTV\Signing\dragon-tv-dev.p12` et son mot de passe restent privés. Sauvegarder la clé et conserver le mot de passe séparément. Ne jamais les committer, ni les envoyer dans une conversation. Les secrets Actions sont `DRAGON_SIGNING_KEY` et `DRAGON_SIGNING_PASSWORD`, la variable publique est `DRAGON_SIGNING_CERT_SHA256`. Une fois configurés, lancer le workflow depuis Actions > Build Dragon Stream alpha > Run workflow sur main.

## Nouveautés alpha03

- Prise en charge des versions Dragon TV alpha par le parseur utilisé à l'ouverture des paramètres et au démarrage. Les anciennes migrations Wholphin ne sont plus rejouées sur les versions Dragon TV indépendantes.
- APK DEV optimisé avec R8, ressources réduites, exécution non débogable. Identifiant Android inchangé (`fr.dragon.tv.debug`).
- Chargement parallèle des requêtes indépendantes de démarrage. Évite une requête de métadonnées publiques redondante lors d'un changement Bonfire si les données serveur sont déjà connues. Les validations des PIN et de l'identité restent obligatoires.
- Avatars : URL Bonfire (y compris GetAvatar HTTP(S)), miniature locale avec clé de cache, image Jellyfin de secours, puis initiale et couleur du profil. Chargeur d'images indépendant sans jeton Jellyfin.
- Tests de régression de l'initialisation des paramètres, du parseur de versions et des avatars. Réutilisation des tests HTTP Bonfire de l'alpha02. Vérification du nom Android, du caractère non débogable, de la signature et de la présence du mapping R8 dans la CI.
- Les gains de fluidité doivent être mesurés sur la TV : l'émulateur GitHub n'a pas démarré dans le délai de l'essai alpha02. Aucun changement de Home Screen Sections dans cette version.

## Nouveautés alpha02

- Bonfire 2.1.4 : accepte les réponses PascalCase et camelCase pour les profils, les informations API et le changement de profil. Les identifiants GUID compacts et canoniques sont validés ; un état PIN absent ou une identité incorrecte est refusé.
- Nom Android debug : Dragon TV (DEV). Dialogue de connexion traduit en français et erreurs de contrat sans données brutes.
- Tests de contrat supplémentaires. Publication en préversion GitHub, avec un APK universel et son empreinte SHA-256, après une compilation et des tests réussis.

## Lot alpha

- Démarrage sur le sélecteur d'utilisateur/profil, y compris au retour dans l'application. Le changement de profil est accessible par l'avatar du menu latéral Wholphin.
- Détection de Bonfire : GET /plugins/profiles/info. Repli vers le sélecteur Jellyfin si Bonfire est absent (404) ou désactivé. Les autres erreurs ne déclenchent pas un contournement du sélecteur.
- Première connexion Jellyfin par mot de passe ou Quick Connect selon cette base ; liste et changement par l'API Bonfire sous le jeton de l'utilisateur. Clavier PIN numérique 4 à 8 chiffres avec validation explicite.
- L'appel de changement contrôle l'identité renvoyée, puis le client Jellyfin se reconnecte avec le nouveau jeton. L'ancien jeton est retiré de la sélection locale, et la fermeture de l'ancienne session est tentée après enregistrement de la nouvelle. Une erreur de déconnexion distante n'est pas assimilée à un succès de déconnexion. Les anciens profils ne sont pas supprimés, ce qui conserve leurs préférences locales.
- Sélection des profils avec avatars Bonfire (route d'image du serveur configuré) et repli sur l'initiale. Avatar personnalisé Dragon TV provisoire, palette violette et turquoise.
- Interface native française/anglaise ajoutée à Wholphin. Lecteur et écrans existants conservés, sans intégration HSS à ce stade.
- Désactivation de la mise à jour depuis le dépôt Wholphin, des deep links d'origine avant la sélection du profil et de la sauvegarde Android des données de l'application.

## Générer l'APK de test

La distribution est un **correctif reproductible** et non une copie complète du dépôt. Le script télécharge la base exacte et applique le correctif sans modifier un checkout différent ou sale.

Sur Linux, avec Git, Java 21 et SDK Android (consulter le catalogue `gradle/libs.versions.toml` du dépôt amont), exécuter :

```bash
bash scripts/apply.sh
cd wholphin
./gradlew :app:testDefaultDebugUnitTest --tests '*BonfireContractTest' --tests '*BonfireHttpTest' --tests '*DragonRegressionTest' --tests '*VersionCompareTests' --tests '*DragonUpdateTest' --tests '*HomeScreenSectionsTest' --tests '*DragonNavigationTest' --tests '*DragonWatchContractTest' --tests '*DragonWatchHttpTest' --tests '*DragonStartupTest' --tests '*DragonPerformanceTest' --tests '*DragonDialogFocusTest' --tests '*DragonTvMenuTest' --tests '*TestMainActivityViewModel.startup*' --no-daemon
./gradlew :app:assembleDefaultDebug --no-daemon
```

Le workflow `.github/workflows/build.yml` reprend ces opérations sur un runner GitHub, avec la configuration Android de Wholphin. Le workflow **Build Dragon TV alpha** se déclenche sur les commits de `main` et peut également être relancé manuellement dans Actions. Le workflow dépose les rapports de validation et, si la signature définitive est configurée et vérifiée, l'APK universel DEV optimisé. Aucun secret serveur Jellyfin n'est nécessaire pour la compilation. Le job de publication crée une [préversion DEV GitHub](https://github.com/floxiby/DragonTV/releases) après succès de la compilation et des tests sur main. Télécharger uniquement `DragonTV-DEV.apk`. La première installation permanente peut exiger une dernière désinstallation de l'ancienne Dragon TV DEV (réglages locaux perdus, données Jellyfin conservées). Les mises à jour suivantes utiliseront le même certificat. Les bibliothèques de décodage natives optionnelles MPV/FFmpeg/AV1 demandent une étape supplémentaire ; ne pas supposer qu'elles sont incluses dans cet APK de base.

## Essais à réaliser avant toute utilisation courante

1. Installer parallèlement à Wholphin, associer un serveur classique : login, Quick Connect, navigation, lecture, changement d'utilisateur et relance.
2. Associer un serveur Jellyfin avec Bonfire : connexion initiale, profils visibles, avatar GetAvatar synchronisé, sélection sans PIN, PIN valide, PIN vide ou erroné, refus serveur, limitation des tentatives, compte principal.
3. Vérifier le changement depuis l'accueil et après relance. Tester deux profils avec historiques, favoris, restrictions et bibliothèques différents. Vérifier les requêtes sous le nouvel identifiant de session ; aucun retour par Back, lien externe ou ancien cache ne doit donner accès à un autre compte.
4. Vérifier l'expiration du jeton, l'indisponibilité réseau, le retrait/désactivation de Bonfire, les versions API 1/2, le changement de serveur et le renouvellement des jetons.
5. Contrôler fluidité D-pad, position du focus, PIN à la télécommande, lecture directe et transcodage sur la vraie télévision.

## Limites / décisions alpha

- Verrouillage Bonfire au lancement/retour, pas encore le minutage d'inactivité `lockoutMinutes`. Ne pas utiliser cette alpha comme garantie de contrôle parental ; vérifier aussi les recommandations Android TV, la reprise après lecteur externe et les éventuels chemins d'authentification hors du sélecteur.
- Les jetons utilisent pour l'instant le stockage privé de Wholphin ; sauvegarde Android désactivée. Un audit du stockage et des journaux, et une gestion plus robuste des erreurs de session doivent précéder une release.
- Pour cette alpha les liens de lecture depuis d'autres applications sont désactivés pour empêcher de contourner le sélecteur. L'icône est une proposition originale provisoire.
- Compatibilité annoncée Jellyfin avec/sans Bonfire, mais pas de test réel du serveur 12.4 ou des autres versions. Les fonctionnalités de Bonfire en dehors de la sélection (création, configuration des foyers, verrouillage inactif) ne sont pas couvertes.
- Aucune mise à jour effectuée sur Jellyfin. Le dépôt Dragon TV est indépendant des plugins serveur.

## Validation effectuée

- Vérification des SHA des fichiers amont lus par rapport à l'arbre Git du tag.
- Application du diff Git à une copie locale des fichiers source amont concernés ; vérification octet par octet du résultat.
- Validation XML des ressources modifiées et contrôle syntaxique du script Bash.
- Les CI alpha01 et alpha02 ont réussi ; l'alpha02 a été installée et utilisée sur une TV. Les tests HTTP de Bonfire ont réussi dans la branche QA alpha02. Pour l'alpha03, vérifications locales de l'application du correctif et des ressources XML ; tests et compilation via CI. L'alpha03 a été validée sur la télévision du testeur. Les [tests de régression et la compilation de la 0.1.1 ont réussi](https://github.com/floxiby/DragonTV/actions/runs/52856936330), avec vérification de l’APK optimisé. Ce premier essai n’a pas publié d’APK : la clé permanente restait à configurer. La [publication signée 0.1.1-alpha01](https://github.com/floxiby/DragonTV/actions/runs/52929832683) a ensuite réussi et l'installation sur la télévision a été validée. Les [tests et la publication signée de la 0.2.0-alpha02](https://github.com/floxiby/DragonTV/actions/runs/52950245188) ont réussi ; la version a été testée et validée sur la télévision du testeur.

## Roadmap validée

- 0.1.0 : sélecteur Bonfire et expérience de base, lecture native, tests et stabilisation. Validée (alpha03).
- 0.1.1 : signature permanente, mise à jour intégrée et diagnostic local. Validée (alpha01).
- 0.2.0 : synchronisation Home Screen Sections et repli sur l'accueil natif ; Studio Collections / Collection Shuffle. Validée (alpha02).
- 0.3.0 : identité Dragon Stream et navigation améliorée. Validée (alpha01).
- 0.4.0 : Watch Control / Watch Finder ; démarrage plus rapide et Paramètres en dernier. Intégrations publiées en DEV ; validation TV à confirmer.
- 0.5.0 : Media Support, reporté avec les autres intégrations jusqu’à finalisation des plugins.
- 0.6.0 : optimisation, accessibilité et personnalisation. Publiée en DEV ; validation TV à confirmer.
- 0.7.0 : intégrations utilisateur natives. En cours de validation.
- 0.8.0 : finalisation de l’interface.
- 1.0.0-RC : tests de stabilité et sécurité.
- 1.0.0 : release stable.
