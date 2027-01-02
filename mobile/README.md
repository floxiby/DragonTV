# Dragon Stream Mobile 0.0.2

Version de test sur la base de [Moonfin Core 3.2.0](https://github.com/Moonfin-Client/Moonfin-Core/tree/d0eb05edd1cef0602fbb4483dc924f878547f00c). Le projet TV reste indépendant. Aucun envoi vers un store ou un canal de mise à jour.

## Essai

- Android. Décompresser l’artefact Android et ouvrir l’APK signé avec la clé de test du runner. Une autre compilation pourra nécessiter une désinstallation et effacer les données locales de cette version.
- iPhone. Extraire l’IPA non signé et le signer avec son propre compte avant installation. Si l’outil de signature le propose, enlever les extensions de widgets lors d’un essai avec un compte gratuit. Les services push sont désactivés.
- Web. Extraire le ZIP Web à la racine d’un site HTTPS dédié. Servir les fichiers .wasm avec le type application/wasm. Utiliser une adresse Jellyfin HTTPS autorisée depuis cette origine. Le fichier config.json peut préremplir defaultServerUrl. Aucun déploiement automatique. Les capacités vidéo dépendent du navigateur.

Choisir « Ajouter un serveur », entrer l’URL complète de Jellyfin puis se connecter. Vérifier la bibliothèque, une recherche, la lecture, le passage en paysage, la sélection audio et les sous-titres. Quitter après quelques minutes d’un film, relancer et contrôler la reprise avec le même profil. Vérifier également la déconnexion. Avec Bonfire, contrôler le choix du profil au démarrage puis depuis le menu du compte, le refus d’un PIN faux et le changement de bibliothèque et de progression. Sans Bonfire, vérifier l’accès direct à Jellyfin.

## Compilation reproductible à partir de la révision indiquée

Depuis la racine de cette branche, sous Linux avec Git, Python 3, ImageMagick, Flutter 3.47.9 et les outils Android (JDK 17) :

```sh
git clone --branch 3.2.0 --depth=1 https://github.com/Moonfin-Client/Moonfin-Core.git core
bash mobile/prepare.sh core
cd core
flutter pub get
flutter gen-l10n
flutter test --dart-define=DISTRIBUTION_CHANNEL=apk test/dragon_profiles_test.dart test/dragon_mobile_test.dart test/util/server_url_test.dart test/ui/screens/auth/login_quick_connect_test.dart
flutter build apk --release --flavor mobile --dart-define=DISTRIBUTION_CHANNEL=apk
flutter build web --wasm --release --no-web-resources-cdn
```

L’archive source de GitHub Actions contient déjà les modifications appliquées. Dans cette archive, commencer à flutter pub get. Les étapes macOS et les contrôles de chaque paquet figurent dans [le workflow](../.github/workflows/mobile.yml). Les sorties restent dans les artefacts temporaires de la compilation.

## Licence

Moonfin Core et ses modifications sont distribués sous GNU GPL v3 ou ultérieure. Le fichier LICENSE de Moonfin est inclus dans les sources produites. Conserver les crédits et fournir aux destinataires de chaque version les sources correspondantes, y compris les scripts de compilation. Les icônes Dragon Stream proviennent du dossier branding du projet TV.
