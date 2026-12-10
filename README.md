# Arbitro — app Garmin (tennis + padel)

Compteur de score tennis et padel pour **Forerunner 265 / 265 Music** (identifiant Garmin `fr265`).
Le match est enregistré comme une activité Garmin, avec le score final dans le résumé.

## Organisation du dossier

| Élément | Rôle |
|---|---|
| `manifest.xml` | Identité de l'app, montre visée, permissions |
| `monkey.jungle` | Fichier de projet lu par le compilateur |
| `source/` | Code Monkey C (détail en fin de document) |
| `resources/`, `resources-fr265/` | Textes, icônes, champs ajoutés à l'activité |
| `developer_key` | Clé privée qui signe l'app. À garder, à ne jamais partager |
| `bin/` | Fichiers compilés. Créé à la compilation, jamais versionné |

## A. Préparer l'ordinateur (une seule fois)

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
