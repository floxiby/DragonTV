# Dragon TV 0.1.0-alpha03

**Statut : version de développement.** L'alpha02 a été validée sur une TV avec Bonfire 2.1.4.0, mais a révélé des lenteurs, un crash des paramètres et des avatars manquants. L'alpha03 traite ces régressions ; son APK est publié uniquement après réussite des tests et de la compilation.

Application Android TV / Google TV dérivée de Wholphin. Base : [Wholphin v1.1.2](https://github.com/damontecres/Wholphin/tree/v1.1.2), commit `c530f5c5f6092880fb21ab29b4f300a74aa66b3b`. Licence GPL-2.0 : voir LICENSE et le dépôt source amont. Les noms, crédits et licences amont sont conservés dans le code. L'application a un identifiant indépendant (`fr.dragon.tv.debug` en debug, `fr.dragon.tv` en release).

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
- Désactivation de la mise à jour automatique depuis Wholphin, des deep links d'origine avant la sélection du profil et de la sauvegarde Android des données de l'application.

## Générer l'APK de test

La distribution est un **correctif reproductible** et non une copie complète du dépôt. Le script télécharge la base exacte et applique le correctif sans modifier un checkout différent ou sale.

Sur Linux, avec Git, Java 21 et SDK Android (consulter le catalogue `gradle/libs.versions.toml` du dépôt amont), exécuter :

```bash
bash scripts/apply.sh
cd wholphin
./gradlew :app:testDefaultDebugUnitTest --tests '*BonfireContractTest' --tests '*BonfireHttpTest' --tests '*DragonRegressionTest' --tests '*VersionCompareTests' --no-daemon
./gradlew :app:assembleDefaultDebug --no-daemon
```

Le workflow `.github/workflows/build.yml` reprend ces opérations sur un runner GitHub, avec la configuration Android de Wholphin. Le workflow **Build Dragon TV alpha** se déclenche sur les commits de `main` et peut également être relancé manuellement dans Actions. L'artefact zip contiendra les APK DEV optimisés, selon les architectures générées par Wholphin. Aucun secret serveur Jellyfin n'est nécessaire pour la compilation. Le job de publication crée une [préversion DEV GitHub](https://github.com/floxiby/DragonTV/releases) après succès de la compilation et des tests sur main. Télécharger uniquement `DragonTV-DEV.apk`. Les clés de signature debug peuvent différer entre runners : si Android refuse la mise à jour, désinstaller l'ancienne Dragon TV DEV avant de réinstaller (réglages locaux perdus, données Jellyfin conservées). Les bibliothèques de décodage natives optionnelles MPV/FFmpeg/AV1 demandent une étape supplémentaire ; ne pas supposer qu'elles sont incluses dans cet APK de base.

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
- Les CI alpha01 et alpha02 ont réussi ; l'alpha02 a été installée et utilisée sur une TV. Les tests HTTP de Bonfire ont réussi dans la branche QA alpha02. Pour l'alpha03, vérifications locales de l'application du correctif et des ressources XML ; tests et compilation via CI. La première validation TV de l'alpha03 reste à effectuer.

## Roadmap validée

- 0.1.0 : sélecteur Bonfire et expérience de base, lecture native, tests et stabilisation.
- 0.2.0 : peau graphique et navigation Wholphin améliorées.
- 0.3.0 : synchronisation Home Screen Sections et repli sur l'accueil Wholphin ; Studio Collections / Collection Shuffle.
- 0.4.0 : Watch Control / Watch Finder.
- 0.5.0 : Media Support.
- 0.6.0 : optimisation, accessibilité et personnalisation.
- 1.0.0 : release stable.
