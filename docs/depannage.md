# Dépannage : erreurs rencontrées

[← Retour au README](../README.md)

| # | Symptôme | Cause | Correction |
|---|---|---|---|
| 1 | Sysprep : erreur `0x139F` | Mises à jour en attente de redémarrage | Terminer Windows Update, redémarrer, relancer Sysprep |
| 2 | Écran noir « Start PXE over IPv4 » | Pont VMware sur la mauvaise carte, pas de réponse DHCP | `VMnet0` sur la carte Ethernet physique, DHCP actif |
| 3 | `PXE-E23` | `wdsmgfw.efi` absent de `Boot\x64` | Copier le fichier depuis `System32\RemInst\boot\x64` |
| 4 | « Client WDS partiellement déconseillé » | `boot.wim` de Windows 11 | Utiliser le `boot.wim` de Windows 10 |
| 5 | Assistant de capture au lieu du déploiement | Image de démarrage créée comme image de capture | Ajouter le `boot.wim` tel quel, supprimer les images de capture |
| 6 | DISM : erreur 87 | `/Image-file` invalide | `/ImageFile` |
| 7 | DISM : erreur 123 | `<fichier>` recopié tel quel | Remplacer par le vrai nom (`win11.wim`) |
| 8 | Service `WDSServer` qui refuse de démarrer | À diagnostiquer | Voir ci-dessous |

## Le service WDS ne démarre pas
Dans l'ordre :

```powershell
wdsutil /Start-Server                 # affiche souvent la raison exacte
Get-PSDrive C | Select Used, Free     # l'image win11 fait 40 Go : garder au moins 10 Go libres
Get-WinEvent -FilterHashtable @{LogName='System'; Level=2} -MaxEvents 8 | Format-List TimeCreated, ProviderName, Id, Message
```

Si DHCP et WDS tournent sur la même machine, WDS ne doit pas écouter sur le port DHCP :

```powershell
wdsutil /Set-Server /UseDhcpPorts:No /DhcpOption60:Yes
wdsutil /Start-Server
```

En dernier recours, redémarrer la VM, puis `Get-Service WDSServer`.

Le script [`Check-WDS.ps1`](../scripts/powershell/Check-WDS.ps1) regroupe plusieurs de ces vérifications.
