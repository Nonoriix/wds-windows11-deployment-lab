# Étape 2 – Sysprep

[← Retour au README](../README.md) · [← Réseau](01-reseau.md) · [Capture DISM →](03-capture-dism.md)

## Objectif
Généraliser la VM Windows 11 de référence (supprimer le nom de machine et le SID) avant de la capturer.

## Avant de lancer
1. Terminer toutes les mises à jour Windows Update et redémarrer jusqu'à « Vous êtes à jour ».
2. Utiliser un compte administrateur local.
3. Prendre un **snapshot** de la VM.

## Commande
```bat
C:\Windows\System32\Sysprep\sysprep.exe /oobe /generalize /shutdown
```
La VM s'éteint. Elle ne doit **plus redémarrer sous Windows** avant la capture.

## L'erreur rencontrée
Sysprep refuse de valider l'installation. Le journal `C:\Windows\System32\Sysprep\Panther\setupact.log` indique : *une ou plusieurs mises à jour nécessitent un redémarrage* (code `0x139F`).

![Erreur Sysprep](../images/screenshots/sysprep-erreur.png)

![Journal setupact.log](../images/screenshots/sysprep-log-0x139f.png)

## Correction
Terminer les mises à jour, redémarrer, puis relancer Sysprep. Si l'erreur persiste, vérifier l'indicateur de redémarrage dans le registre :

```powershell
Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\WindowsUpdate\Auto Update\RebootRequired"
Test-Path "HKLM:\SOFTWARE\Microsoft\Windows\CurrentVersion\Component Based Servicing\RebootPending"
```
