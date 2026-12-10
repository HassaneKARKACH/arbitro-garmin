# Arbitro — app Garmin (tennis + padel)

Compteur de score tennis et padel pour **Forerunner 265 / 265 Music** (identifiant Garmin `fr265`).
Le match est enregistré comme une activité Garmin, avec le score final dans le résumé.

![Arbitro : score de tennis et de padel au poignet](store/arbitro-hero-1440x720.png)

| Accueil | Match |
|:---:|:---:|
| <img src="store/arbitro-capture-accueil.png" alt="Écran d'accueil : choix Tennis ou Padel" width="260"> | <img src="store/arbitro-capture-match.png" alt="Écran de match : points, jeux et serveur" width="260"> |

## Organisation du dossier

| Élément | Rôle |
|---|---|
| `manifest.xml` | Identité de l'app, montre visée, permissions |
| `monkey.jungle` | Fichier de projet lu par le compilateur |
| `source/` | Code Monkey C (détail en fin de document) |
| `resources/`, `resources-fr265/` | Textes, icônes, champs ajoutés à l'activité |
| `developer_key` | Clé privée qui signe l'app. À garder, à ne jamais partager |
| `bin/` | Fichiers compilés. Créé à la compilation, jamais versionné |
| `store/` | Images de la fiche Connect IQ Store |
| `.github/workflows/ci.yml` | Tests et export automatiques (voir F) |
| `tools/store_upload.py` | Envoi d'une version au Connect IQ Store (voir F) |

## A. Préparer (une seule fois)

1. Installer **Visual Studio Code** et **Java 11 ou plus** (JRE/JDK).
2. Télécharger le **Connect IQ SDK Manager** : https://developer.garmin.com/connect-iq/sdk/
   (Windows : zip ; Mac : dmg). Le lancer, terminer la configuration initiale (compte Garmin),
   télécharger le dernier SDK et l'appareil **Forerunner 265**, répondre « Yes » pour l'activer, fermer.
   Sans cet appareil, la compilation échoue avec `Invalid device id specified: 'fr265'`.
3. Dans VS Code : Extensions → chercher « Monkey C » (éditeur Garmin) → Installer → redémarrer.
4. Palette de commandes (Ctrl+Maj+P ; Cmd+Maj+P sur Mac) :
   - `Monkey C: Verify Installation`
   - `Monkey C: Generate a Developer Key`, seulement s'il n'y a pas encore de `developer_key`.
     Garder toujours la même clé : une app signée avec une autre clé n'est plus reconnue comme une mise à jour.
5. Fichier → Ouvrir le dossier → ce dossier `arbitro-garmin` (celui qui contient `monkey.jungle`).

## B. Tester dans le simulateur

- **Lancer l'app** : Run → Run Without Debugging (Ctrl+F5 ; Cmd+F5 sur Mac), choisir `fr265`.
- **Lancer les tests des règles** : ouvrir l'explorateur de tests de VS Code (icône en forme de fiole)
  et lancer les tests sur `fr265`. Les 14 tests de `source/ScoreTests.mc` doivent afficher `PASS`.

## C. Produire les fichiers d'installation

| Fichier | Pour | Commande de la palette |
|---|---|---|
| `bin/Arbitro-fr265.prg` | Copie par câble USB (voir D) | `Monkey C: Build for Device` → `fr265` → dossier `bin` |
| `bin/Arbitro.iq` | Envoi par le Connect IQ Store, sans câble (voir E) | `Monkey C: Export Project` → dossier `bin` |

Les mêmes fichiers en ligne de commande, depuis ce dossier (remplacer `<SDK>` par le dossier du SDK,
indiqué dans `%APPDATA%\Garmin\ConnectIQ\current-sdk.cfg` sous Windows) :

```
java -jar <SDK>/bin/monkeybrains.jar -o bin/Arbitro-fr265.prg -f monkey.jungle -y developer_key -d fr265 -r
java -jar <SDK>/bin/monkeybrains.jar -e -o bin/Arbitro.iq -f monkey.jungle -y developer_key -r
```

## D. Installer par câble USB

1. Brancher la montre en USB.
   - **PC** : elle apparaît dans l'Explorateur de fichiers.
   - **Mac** : la montre utilise le protocole MTP, que le Finder ne lit pas. Installer un outil MTP
     (par exemple OpenMTP, gratuit). Fermer Garmin Express pendant la copie.
2. Copier `bin/Arbitro-fr265.prg` dans le dossier `GARMIN/APPS` de la montre.
3. Débrancher. L'app « Arbitro » apparaît dans la liste des applications/activités.

Pour désinstaller : supprimer le `.prg` du même dossier.

## E. Installer sans câble (Connect IQ Store, app en bêta)

Garmin ne permet pas d'envoyer directement un `.prg` par Bluetooth ou Wi-Fi. Sans câble, l'app doit
passer par le Connect IQ Store. Une app déclarée « bêta » n'est visible que par le compte qui l'a envoyée.

1. Ouvrir la page d'envoi https://apps.garmin.com/en-US/developer/upload, connecté avec
   **le compte Garmin associé à la montre**.
2. Choisir `bin/Arbitro.iq`, déclarer l'app en **bêta**, puis, une fois le fichier validé,
   ajouter la description et les captures d'écran demandées.
3. Ouvrir le tableau de bord https://apps.garmin.com/developer/dashboard, cliquer sur Arbitro
   (les apps bêta sont en bas de la liste) et copier l'adresse de sa page,
   de la forme `https://apps.garmin.com/en-US/apps/<identifiant>`.
4. Ouvrir cette adresse **sur le téléphone** : elle s'ouvre dans l'app Connect IQ, d'où l'on installe.
   L'app arrive sur la montre à la synchronisation suivante.

Limites connues (retours de développeurs sur le forum Garmin, fin 2025) : une app bêta n'apparaît ni dans
la recherche ni dans la liste de ses apps sur le téléphone, d'où le passage par l'adresse de l'étape 3 ;
les adresses du nouveau tableau de bord `apps-developer.garmin.com` ne s'ouvrent pas dans l'app Connect IQ ;
l'installation échoue parfois avec une erreur de serveur. En cas d'échec, le câble (voir D) reste la voie sûre.

Pour une mise à jour : refaire l'export `.iq` avec la même `developer_key`, puis l'envoyer sur la même
fiche avec un nouveau numéro de version.

## F. Compilation automatique (GitHub Actions)

Le fichier `.github/workflows/ci.yml` fait deux choses :

- **À chaque push et pull request** : les tests des règles tournent dans le simulateur.
- **À chaque tag `v*`** : après les tests, `Arbitro.iq` est exporté, signé, et attaché à une release GitHub.

Sans autre réglage, il reste à télécharger `Arbitro.iq` depuis la release et à le déposer sur la fiche
de l'app (voir E). L'envoi automatique au store est décrit plus bas.

**Secret à créer une fois.** La signature a besoin de la `developer_key`, qui ne doit jamais être dans le dépôt.
Elle est fournie au workflow par un secret du dépôt :

1. Copier la clé encodée en base64 dans le presse-papiers.
   - Windows (PowerShell) : `[Convert]::ToBase64String([IO.File]::ReadAllBytes((Resolve-Path developer_key))) | Set-Clipboard`
   - Mac : `base64 -i developer_key | pbcopy`
2. Sur GitHub : Settings → Secrets and variables → Actions → New repository secret.
   Nom : `GARMIN_DEVELOPER_KEY`, valeur : le contenu du presse-papiers.

**Publier une version** :

```
git tag v1.0.0
git push origin v1.0.0
```

**Envoi automatique au store (facultatif, non officiel).** Garmin ne publie pas d'API d'envoi.
`tools/store_upload.py` rejoue les appels du tableau de bord développeur (« Upload New Version »),
connecté avec le compte Garmin. À savoir avant de l'activer :

- ces adresses sont internes à Garmin et peuvent changer sans prévenir ; en cas d'échec, l'envoi à la main reste possible ;
- le compte Garmin ne doit pas avoir de validation en deux étapes, et son mot de passe est confié à GitHub ;
- les conditions d'utilisation de Garmin ne prévoient pas cet usage : à chacun d'en juger pour son compte ;
- la fiche doit déjà exister (premier envoi à la main, voir E), et chaque numéro de version doit être plus grand que les précédents ;
- le texte « What's New » n'est pas rempli : il se complète sur la fiche.

Pour l'activer, dans Settings → Secrets and variables → Actions :

| Type | Nom | Valeur |
|---|---|---|
| Secret | `GARMIN_USERNAME` | E-mail du compte Garmin |
| Secret | `GARMIN_PASSWORD` | Mot de passe du compte Garmin |
| Variable | `GARMIN_STORE_APP_ID` | Identifiant de l'adresse de la fiche, `https://apps.garmin.com/apps/<identifiant>` (ce n'est pas l'id du manifest) |

Ensuite, chaque tag `v1.2.0` envoie `Arbitro.iq` au store comme version `1.2.0`.
Pour vérifier la connexion sans rien envoyer : Actions → CI → Run workflow.

## Utilisation

- **Accueil** : toucher Tennis (haut) ou Padel (bas), ou boutons Haut / Bas.
- **Réglages** : un choix par écran. Balayer vers le haut ou le bas (ou toucher les flèches) pour changer,
  toucher le choix ou le bouton vert pour valider. Retour = étape précédente.
  En double : « Ma position » (gauche ou droite).
- **Qui sert en premier ?** : un seul écran montre les deux camps ; on touche la pastille du joueur qui sert
  le premier jeu. L'autre camp choisit son serveur juste avant son premier jeu de service (et de même à chaque set).
- **Premier match** : deux pages rappellent les gestes (marquer, annuler). Toucher pour avancer, Retour pour passer.
  Elles ne reviennent plus ensuite ; « Aide » dans le menu Pause permet de les revoir.
- **Match** : moitié haute = point pour nous, moitié basse = point pour eux (ou boutons Haut / Bas).
  - Une pastille par joueur, à gauche ou à droite du score selon son côté : MOI (cerclée de blanc), G, D ;
    en simple : MOI et ADV. Pastille verte + balle = le joueur qui sert.
    La flèche à côté de la balle = côté du service (droite ou gauche).
  - Bandeau central : jeux du set ; les petits ronds pleins = sets gagnés.
  - Bandeau violet = moment clé (break, balle de set, balle de match, point décisif).
  - **Balayage vers la gauche = annuler le dernier point.** (Vers la droite = Retour, donc Pause.)
  - Bouton Retour ou Start = Pause : Reprendre, Terminer, Supprimer (avec confirmation), Aide.
- **Fin** : toucher le bas vert (ou Start) pour enregistrer l'activité dans Garmin Connect.
  Retour = annuler le dernier point / reprendre, ou supprimer.
- Un match interrompu est proposé à la reprise au prochain lancement.

## Code source

- `source/Score.mc` : règles (tennis, padel, punto de oro, star point, super tie-break).
- `source/ScoreTests.mc` : tests des règles.
- `source/Flow.mc` : enchaînement des écrans et des menus.
- `source/Views.mc` : dessin des écrans, gestion des appuis et des balayages.
- `source/Recorder.mc` : enregistrement de l'activité et du score.
- `source/App.mc` : démarrage, reprise d'un match interrompu.
