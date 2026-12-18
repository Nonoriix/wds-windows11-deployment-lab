# Étape 6 – Déploiement sur le PC physique

[← Retour au README](../README.md) · [← Image de démarrage](05-image-demarrage.md) · [Dépannage →](depannage.md)

## Déroulé
1. Brancher le ThinkPad au switch et démarrer en PXE (**F12**).
2. Choisir l'**image de démarrage** (Windows 10), pas une image de capture.
3. S'authentifier avec le compte administrateur du serveur WDS.
4. Choisir l'image **win11**.
5. Choisir le disque de destination (supprimer d'anciennes partitions si besoin) et lancer l'installation.
6. Le PC redémarre sur le disque dur et passe par l'OOBE.

![Chargement de boot.wim](../images/photos/pxe-chargement-bootwim.jpg)

![Choix du système](../images/screenshots/wds-choix-systeme.png)

## Installation

![Préparation](../images/photos/installation-preparation.jpg)

![Démarrage des services](../images/photos/installation-demarrage-services.jpg)

## Résultat

![Windows 11 installé](../images/photos/windows11-ecran-verrouillage.jpg)

## Incident : PXE-E23
Le PC trouve le serveur et le fichier à charger, mais le serveur renvoie une erreur TFTP : `wdsmgfw.efi` est absent de `RemoteInstall\Boot\x64`.

![PXE-E23](../images/photos/pxe-e23-erreur-tftp.jpg)

```powershell
Copy-Item "C:\Windows\System32\RemInst\boot\x64\wdsmgfw.efi" "C:\RemoteInstall\Boot\x64\"
Restart-Service WDSServer
```
