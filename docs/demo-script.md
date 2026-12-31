# Script de démo (3 minutes)

## Avant de commencer
- [ ] App installée en **release** ou **profile**, jamais en debug
- [ ] Compte de démo connecté, avec des spots, des favoris et une bio
- [ ] Autorisations caméra et localisation déjà acceptées
- [ ] Second téléphone connecté avec un autre compte, feed ouvert
- [ ] Batterie chargée, luminosité haute, notifications coupées
- [ ] Une répétition complète faite sur le réseau de la salle

## Déroulé

| Temps | Action | À dire |
|---|---|---|
| 0:00 | Ouvrir l'app, faire défiler le feed, liker un spot | Feed vertical ; le like est instantané, l'écriture suit en arrière-plan |
| 0:25 | Toucher la photo, balayer le carrousel, zoomer | Animation Hero, plein écran zoomable |
| 0:50 | Onglet Carte, dézoomer, changer le rayon | Regroupement des marqueurs, recherche par geohash |
| 1:10 | **Mode avion** : le bandeau « Hors ligne » apparaît | L'interface lit toujours la base locale |
| 1:15 | Créer un spot : photo, annotation au doigt, position, publier | Validation en temps réel, dessin avec `CustomPainter` |
| 1:55 | Montrer le badge « en attente » dans le feed et dans « Mes spots » | Le spot et son action sont écrits dans une même transaction |
| 2:05 | Couper le mode avion et ne rien toucher | La synchronisation démarre seule |
| 2:20 | Montrer le spot sur le second téléphone | Même identifiant, donc aucun doublon |
| 2:35 | Partager le spot, ouvrir le lien sur le second téléphone | Share sheet natif et deep link |
| 2:50 | Réglages : passer en sombre, puis en anglais | Choix conservés au redémarrage |

Hors ligne, la recherche d'adresse ne répond pas : utiliser « Ma position » et **vérifier ce passage en répétition**.

Pour ouvrir une fiche par lien depuis un ordinateur :

```bash
adb shell am start -a android.intent.action.VIEW -d "spotshare://spot/<id>"
```

## Plan B
- **Pas de réseau dans la salle** : partage de connexion d'un téléphone.
- **Synchronisation lente** : passer l'app en arrière-plan puis revenir, ce qui relance l'envoi.
- **Lien `https://` qui ouvre le navigateur** : la page propose « Ouvrir dans l'app ».
- **Panne d'appareil** : second téléphone avec le même APK, puis vidéo de la démo enregistrée la veille.
