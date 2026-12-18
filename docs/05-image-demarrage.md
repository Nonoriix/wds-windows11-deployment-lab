# Étape 5 – Image de démarrage

[← Retour au README](../README.md) · [← Import WDS](04-import-wds.md) · [Déploiement →](06-deploiement.md)

## Le problème
Avec le `boot.wim` de Windows 11, le PC affiche : *« La fonctionnalité du client des Services de déploiement Windows est partiellement déconseillée »*, et l'installation ne peut pas aller au bout.

![Message de dépréciation](../images/photos/message-depreciation-wds.jpg)

![boot.wim de Windows 11 hors ligne](../images/screenshots/wds-image-demarrage-win11-hors-ligne.png)

## La solution
Utiliser le `boot.wim` de **Windows 10** (version 10.0.19041, environ 628 Mo). Il lance l'assistant WDS, qui déploie ensuite l'image Windows 11.

1. Supprimer l'ancienne image de démarrage Windows 11.
2. `Images de démarrage`, clic droit, **Ajouter une image de démarrage**, puis le `boot.wim` de Windows 10.
3. Vérifier que l'image est **En ligne**, puis redémarrer le service :

```powershell
Test-Path C:\RemoteInstall\Boot\x64\wdsmgfw.efi
Restart-Service WDSServer
```

![Image de démarrage Windows 10](../images/screenshots/wds-image-demarrage-win10.png)

## Piège : ne pas créer d'image de capture
Utiliser **Créer une image de capture** sur cette image la transforme en assistant de capture : le PC cible affiche alors « Assistant Capture d'image » au lieu de l'installation.

![Image mal nommée](../images/screenshots/wds-proprietes-image-demarrage.png)

![Assistant de capture lancé par erreur](../images/photos/assistant-capture-lance-par-erreur.jpg)

Correction : supprimer les images de capture et ajouter le `boot.wim` tel quel.
