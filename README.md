# nas-maison

Les fichiers du livre **« Ne jetez pas ce vieux PC ! — Fabriquer son NAS et son homelab avec du matériel de récupération »**, de Ian S. Mountain.

Un vieux PC, OpenMediaVault et quelques services libres : partage de fichiers, sauvegarde, filtrage de la publicité, vidéothèque, maison connectée avec Alexa, accès à distance.

## Les services

| Dossier | Service | Chapitre | Adresse |
|---|---|---|---|
| [`services/pihole`](services/pihole) | Filtrage de la publicité | 11 | `http://ADRESSE:8081/admin` |
| [`services/jellyfin`](services/jellyfin) | Films, séries, musique | 12 | `http://ADRESSE:8096` |
| [`services/homeassistant`](services/homeassistant) | Maison connectée | 14 | `http://ADRESSE:8123` |
| [`services/matterhub`](services/matterhub) | Commander Home Assistant avec Alexa | 14 | `http://ADRESSE:8482` |
| [`services/nextcloud`](services/nextcloud) | Nuage personnel, derrière Tailscale | 16 | `https://NOM.ts.net` |

Chaque dossier contient deux textes :

- `compose.yml`, la recette : à coller telle quelle dans **Services > Compose > Files** d'OpenMediaVault. Cochez **Show environment file** pour faire apparaître la zone des réglages ;
- `exemple.env`, les réglages : à coller dans la zone *Environment*, puis à adapter (chemins, adresse, mots de passe).

Ne publiez jamais vos réglages remplis : ils contiennent vos mots de passe.

Les commandes à taper sont réunies dans [`COMMANDES.md`](COMMANDES.md).

## La sauvegarde (chapitre 10)

`scripts/sauvegarde.sh` crée chaque nuit un dossier daté sur un disque externe en EXT4. Les fichiers inchangés sont partagés avec la veille par liens durs. Il garde 7 jours, puis 5 dimanches.

```bash
nano sauvegarde.conf        # indiquez vos chemins
./sauvegarde.sh --essai     # annonce, sans rien écrire
./sauvegarde.sh             # vraie sauvegarde
```

Restaurez un fichier pour de vrai avant de lui faire confiance.

## AutoRip (chapitre 13)

AutoRip numérise les CD audio (FLAC) et les DVD (MKV) depuis un navigateur : <https://github.com/ian-s-mountain/AutoRip>

À utiliser pour vos CD, vos DVD de famille et les disques sans protection. Le contournement des mesures techniques de protection est interdit en France (article L335-3-1 du Code de la propriété intellectuelle).

## Une erreur ?

Voir [`CORRECTIONS.md`](CORRECTIONS.md), ou ouvrez une *Issue* en précisant le chapitre, le message exact et la version du logiciel. Effacez vos mots de passe avant de coller un fichier.

## Licence

Fichiers sous licence MIT. Le texte du livre n'est pas inclus et reste protégé par le droit d'auteur.
