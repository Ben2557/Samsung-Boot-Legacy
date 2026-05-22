# Samsung Boot Legacy

> Animations de démarrage & sons officiels Samsung — de TouchWiz (2010) à One UI 8.0 (2026)

## Compatibilité

| Root Manager | Supporté |
|---|---|
| Magisk v20.4+ | ✅ |
| KernelSU | ✅ |
| Apatch | ✅ |

**Appareils** : Samsung Galaxy (tous modèles sous Android 8+)

## Installation

1. Télécharger le `.zip` depuis les [Releases](../../releases)
2. Flasher via Magisk Manager, MMRL, ou un recovery
3. Utiliser **Vol+** pour sélectionner, **Vol-** pour passer au suivant
4. Redémarrer

## Packs disponibles

| Pack | Appareils | Année |
|---|---|---|
| Samsung Experience 9.0 | Galaxy S9 / S9+ | 2018 |
| _(prochainement)_ TouchWiz 2010 | Galaxy S i9000 | 2010 |
| _(prochainement)_ One UI 1.0 | Galaxy S10 | 2019 |
| _(prochainement)_ One UI 7.0 | Galaxy S25 | 2025 |
| … | … | … |

## Structure des fichiers système installés

```
/system/media/
├── bootsamsung.qmg        ← animation de démarrage
├── bootsamsungloop.qmg    ← boucle pendant le boot
├── shutdown.qmg           ← animation d'extinction
└── audio/ui/
    ├── PowerOn.ogg        ← son démarrage (optionnel)
    └── PowerOff.ogg       ← son extinction (optionnel)
```

## Désinstallation

Désactiver ou supprimer le module depuis Magisk Manager / MMRL, puis redémarrer.

## Changelog

### v2.0
- Réécriture complète (update-binary moderne, customize.sh)
- Menu interactif par volume keys
- Détection automatique Samsung/non-Samsung
- Option d'installation des sons séparée
- Compatible KernelSU et Apatch

### v1.0
- Release initiale (Samsung Experience 9.0 uniquement)

## Crédits

- Module par **Benj2557**
- Animations & sons : propriété de Samsung Electronics
