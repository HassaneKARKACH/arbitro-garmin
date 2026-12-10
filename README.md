# Arbitro

Une petite app Garmin pour compter les points au tennis et au padel, directement au poignet.
Le match est enregistré comme une activité Garmin, avec le score final dans le résumé.

![Arbitro : score de tennis et de padel au poignet](store/arbitro-hero-1440x720.png)

| Accueil | Match |
|:---:|:---:|
| <img src="store/arbitro-capture-accueil.png" alt="Écran d'accueil : choix Tennis ou Padel" width="260"> | <img src="store/arbitro-capture-match.png" alt="Écran de match : points, jeux et serveur" width="260"> |

## Comment ça marche

- **Accueil** : Tennis en haut, Padel en bas. La version installée est écrite en petit tout en bas.
- **Réglages** : un choix par écran. On balaie pour changer, on touche pour valider.
- **Qui sert ?** : on touche le joueur qui sert le premier jeu.
- **En match** : la moitié haute donne le point à nous, la moitié basse à eux. Les boutons Haut et Bas font pareil.
- **Oups, mauvais point** : un balayage vers la gauche annule le dernier point.
- **Pause** : bouton Retour ou Start. De là on reprend, on termine, on supprime ou on relit l'aide.
- **Fin du match** : on touche le bas vert (ou Start) et l'activité part dans Garmin Connect.

Pour lire l'écran de match :

- la pastille verte avec la balle, c'est le joueur qui sert, et la flèche indique de quel côté ;
- le bandeau du milieu donne les jeux du set, les petits ronds pleins les sets gagnés ;
- un bandeau violet signale un moment clé : break, balle de set, balle de match, point décisif.

Au premier match, deux pages montrent les gestes. Et si l'app est fermée en plein match, elle propose de le reprendre au lancement suivant.

## Bricoler le code

Il faut VS Code, Java 11 ou plus, l'extension **Monkey C** et le SDK Connect IQ, à installer avec le
[SDK Manager](https://developer.garmin.com/connect-iq/sdk/) en pensant à télécharger l'appareil Forerunner 265.

Ensuite on ouvre le dossier dans VS Code :

- **Lancer l'app** : Ctrl+F5, puis `fr265`. Elle s'ouvre dans le simulateur.
- **Lancer les tests** : depuis l'explorateur de tests. Il y en a 14, dans `source/ScoreTests.mc`, et ils couvrent les règles.
- **Clé de signature** : `Monkey C: Generate a Developer Key`, une seule fois. Garde-la précieusement et hors du dépôt, parce qu'une app signée avec une autre clé n'est plus reconnue comme une mise à jour.

Pour compiler à la main (`<SDK>` étant le dossier du SDK) :

```
java -jar <SDK>/bin/monkeybrains.jar -o bin/Arbitro-fr265.prg -f monkey.jungle -y developer_key -d fr265 -r
java -jar <SDK>/bin/monkeybrains.jar -e -o bin/Arbitro.iq -f monkey.jungle -y developer_key -r
```

Le `.prg` sert pour la copie par câble, le `.iq` pour le store.

## Mettre l'app sur la montre

**Par câble.** On branche la montre et on copie `bin/Arbitro-fr265.prg` dans `GARMIN/APPS`.
Sur Mac, le Finder ne voit pas la montre : il faut un outil MTP comme OpenMTP.

**Sans câble.** Il faut passer par le Connect IQ Store, en déclarant l'app en bêta pour qu'elle ne soit visible que par son compte :

1. Envoyer `bin/Arbitro.iq` sur https://apps.garmin.com/en-US/developer/upload en cochant « bêta ».
2. Ouvrir la page de l'app sur le téléphone. Elle s'ouvre dans l'app Connect IQ, et on installe de là.

Une app bêta n'apparaît pas dans la recherche, d'où le passage par son adresse.
Autre piège : le store ne met à jour que les apps installées depuis le store. Si une copie par câble traîne dans `GARMIN/APPS`, il faut la supprimer.

## Dans le dépôt

| Élément | Rôle |
|---|---|
| `source/Score.mc` | Les règles : tennis, padel, punto de oro, star point, super tie-break |
| `source/ScoreTests.mc` | Les tests des règles |
| `source/Flow.mc` | L'enchaînement des écrans et des menus |
| `source/Views.mc` | Le dessin des écrans, les appuis et les balayages |
| `source/Recorder.mc` | L'enregistrement de l'activité et du score |
| `source/App.mc` | Le démarrage et la reprise d'un match interrompu |
| `resources/`, `resources-fr265/` | Textes, icônes, champs ajoutés à l'activité |
| `store/` | Les images de la fiche Connect IQ Store |
