# Samsung Boot Legacy

> Animations de démarrage et d'extinction, et sons d'origine Samsung, du Galaxy S (2010) au Galaxy S21 (2021)

Choisissez une animation, un son, ou les deux, et mélangez les générations comme vous voulez.

## Compatibilité

| Root Manager | Supporté |
|---|---|
| Magisk v20.4+ | ✅ |
| KernelSU | ✅ |
| Apatch | ✅ |

**Appareils** : Samsung Galaxy sous Android 8 ou plus. Testé sur Galaxy S23+ (One UI 5.1, Android 13).

## Installation

1. Télécharger le `.zip` depuis les [Releases](../../releases)
2. L'installer depuis votre gestionnaire de modules
3. Répondre avec les touches de volume :
   - **Vol-** passe au choix suivant (la liste recommence à la fin)
   - **Vol+** choisit
4. Vérifier le récapitulatif, puis redémarrer

Le menu demande d'abord l'animation, puis le son. Le son d'origine de l'animation est proposé en premier, suivi de « Aucun son » et de tous les autres. Sans réponse pendant 20 secondes, l'installation est annulée et rien n'est modifié.

## Animations

| Animation | Années | Taille | Son d'origine |
|---|---|---|---|
| Galaxy S10 / S20 / S21 | 2019-2021 | 1080 × 2400 | Galaxy S21 |
| Galaxy S8 / S9 | 2017-2018 | 1440 × 2960 | Galaxy S9 |
| Galaxy S7 | 2016 | 1440 × 2560 | Galaxy S7 |
| Galaxy S5 / S6 | 2014-2015 | 1440 × 2560 | Galaxy S6 |
| Galaxy S3 / S4 | 2012-2013 | 1080 × 1920 | Galaxy S4 |
| Galaxy S2 | 2011 | 480 × 800 | Galaxy S2 |
| Galaxy S | 2010 | 480 × 800 | Galaxy S |

> Une animation est faite pour une taille d'écran. Si la vôtre est différente, elle peut être mal cadrée, trop petite ou ne pas s'afficher.

## Sons

Galaxy S21, S20, S10, S9, S8, S7, S6, A5 (2015), S5, S4, S3, S2 et S, plus un bonus : ExtremeROM.

Les sons des Galaxy S10, S20 et S21 ne comprennent pas de son d'extinction : le téléphone garde le sien.

## Fichiers installés

```
/system/media/
├── bootsamsung.qmg        ← animation de démarrage
├── bootsamsungloop.qmg    ← boucle pendant le démarrage
├── shutdown.qmg           ← animation d'extinction
└── audio/ui/
    ├── PowerOn.ogg        ← son de démarrage
    └── PowerOff.ogg       ← son d'extinction
```

Seuls les fichiers choisis sont installés. Une nouvelle installation remplace le choix précédent.

## Ajouter un pack

1. Déposer les fichiers dans `animations/<dossier>/` et `sounds/<dossier>/`
2. Ajouter une ligne dans `ANIMATIONS` ou `SOUNDS`, au début de `customize.sh`

## Désinstallation

Désactiver ou supprimer le module depuis votre gestionnaire, puis redémarrer.

## Changelog

### v1.1
- 7 animations et 14 jeux de sons, du Galaxy S au Galaxy S21, avec un bonus ExtremeROM
- Animation et son au choix, indépendants l'un de l'autre, ou l'un sans l'autre
- Récapitulatif avant l'installation, et annulation sans rien modifier
- Touches de volume plus fiables

### v1.0
- Première version (Samsung Experience 9.0 uniquement)

## Crédits

- Module par **@Benj2557**
- Animations et sons : propriété de Samsung Electronics
- Sons du bonus : ExtremeROM
