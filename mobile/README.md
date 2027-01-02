# Dragon Stream Mobile 0.2.0

Version de test sur la base de [Moonfin Core 3.2.0](https://github.com/Moonfin-Client/Moonfin-Core/tree/d0eb05edd1cef0602fbb4483dc924f878547f00c). Le projet TV reste indépendant. Aucun envoi vers un store ou un canal de mise à jour.

## Installer et mettre à jour

Utiliser le paquet **DragonStream-Applications-0.2.0** du traitement de signature. Extraire hors du site, puis lancer Mettre-a-jour.cmd sur le serveur Windows. L’ancien www est sauvegardé à côté du nouveau. Conserver config.json, le chemin /dragon-stream/ et le bouton Jellyfin. Pour un premier déploiement, consulter [le guide Applications](../applications/INSTALLATION.txt).

- Android. Installer **Dragon Stream Mobile** à côté de la 0.0.3 et se reconnecter une fois. Le prototype garde ses préférences et ses fichiers locaux. Les futures mises à jour devront utiliser le même identifiant fr.floxiby.dragonstream.phone et la même clé, avec un numéro de compilation supérieur à 20.
- Dans Paramètres, À propos, consulter les nouveautés ou rechercher une version plus récente. Le serveur Jellyfin en HTTPS doit héberger /dragon-stream/mobile-release.json et le dossier applications. Le téléchargement est soumis à confirmation. Annuler toute demande de désinstallation.
- Le lecteur regroupe qualité, pistes et sous-titres dans le bouton de réglage vidéo. La rotation dépend du téléphone. Lors d’une pause ou du passage en arrière-plan, le lecteur signale aussi la position à Jellyfin.
- iPhone. Installer la PWA selon [la procédure Caddy](INSTALLATION.txt). Extraire le paquet Web sur le serveur Windows. Aucun IPA à signer. Le site répond sous `/dragon-stream/` et les requêtes vers Jellyfin gardent leur URL habituelle.
- Les deux formats partagent la même archive source Flutter, le même numéro de version, le choix du profil, la navigation et les écrans de lecture. Les options réservées au lecteur natif, dont le téléchargement hors ligne, dépendent du support du navigateur.

Choisir « Ajouter un serveur », entrer l’URL complète de Jellyfin puis se connecter. Vérifier la bibliothèque, une recherche, la lecture, le passage en paysage, la sélection audio et les sous-titres. Quitter après quelques minutes d’un film, relancer et contrôler la reprise avec le même profil. Vérifier également la déconnexion. Avec Bonfire, contrôler le choix du profil au démarrage puis depuis le menu du compte, le refus d’un PIN faux et le changement de bibliothèque et de progression. Sans Bonfire, vérifier l’accès direct à Jellyfin.

## Signature

Pour la 0.2.0, lancer [Finaliser.cmd](../scripts/Finaliser.cmd) depuis une copie de la branche sur le PC de signature avec Java et GitHub CLI. Ce fichier lance Signature-Mobile.ps1, relance les tâches de signature et télécharge le paquet validé sur le Bureau. Sauvegarder le fichier PKCS12 chiffré et le mot de passe séparément. Vérifier la variable DRAGON_MOBILE_SIGNING_CERT_SHA256. Les deux secrets DRAGON_MOBILE_SIGNING_KEY et DRAGON_MOBILE_SIGNING_PASSWORD sont réservés au traitement mobile. Ne jamais déposer une clé dans les sources, les artefacts ou le site.

Le traitement [de signature](../.github/workflows/mobile-package.yml) contrôle les essais et l’empreinte avant de livrer un APK. Le fichier .unsigned ne doit jamais être distribué. Les signatures temporaires du test sur émulateur ne sont pas conservées. Pour préparer une autre version, mettre à jour le numéro, la limite de version précédente, les références aux compilations et aux essais, puis publier le site avec son APK signé et le manifeste correspondant.

## Compilation reproductible à partir de la révision indiquée

Depuis la racine de cette branche, sous Linux avec Git, Python 3, ImageMagick, Flutter 3.47.9 et les outils Android (JDK 17) :

```sh
git clone --branch 3.2.0 --depth=1 https://github.com/Moonfin-Client/Moonfin-Core.git core
bash mobile/prepare.sh core
cd core
flutter pub get
flutter gen-l10n
flutter test --dart-define=DISTRIBUTION_CHANNEL=apk test/dragon_mobile_parity_test.dart test/dragon_profiles_test.dart test/dragon_mobile_test.dart test/util/server_url_test.dart test/ui/screens/auth/login_quick_connect_test.dart
flutter build apk --release --flavor mobile --dart-define=DISTRIBUTION_CHANNEL=apk
flutter build web --base-href /dragon-stream/ --wasm --release --no-web-resources-cdn
```

L’archive source de GitHub Actions contient déjà les modifications appliquées. Dans cette archive, commencer à flutter pub get. Les contrôles de chaque paquet figurent dans [le workflow](../.github/workflows/mobile.yml). Les sorties restent dans les artefacts temporaires de la compilation.

## Licence

Moonfin Core et ses modifications sont distribués sous GNU GPL v3 ou ultérieure. Le fichier LICENSE de Moonfin est inclus dans les sources produites. Conserver les crédits et fournir aux destinataires de chaque version les sources correspondantes, y compris les scripts de compilation. Les icônes Dragon Stream proviennent du dossier branding du projet TV.
