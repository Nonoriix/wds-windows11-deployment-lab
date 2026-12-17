# Étape 3 – Capture avec DISM

[← Retour au README](../README.md) · [← Sysprep](02-sysprep.md) · [Import dans WDS →](04-import-wds.md)

## Principe
La VM de référence démarre sur l'**ISO Windows 11**. L'invite de commandes WinPE (lecteur `X:`) permet de capturer le disque `C:` dans un fichier `.wim`, stocké sur un second disque virtuel de 200 Go.

![Boot Manager UEFI de la VM](../images/screenshots/vmware-boot-manager-efi.png)

## Préparer le disque de stockage
```text
diskpart
list disk
select disk 1
convert gpt
create partition primary
format fs=ntfs quick label=Master
assign letter=M
list vol
exit
```
> ⚠️ Vérifiez le numéro de disque avec `list disk` : `convert gpt` et `format` effacent le disque sélectionné. Vérifiez aussi avec `list vol` que `C:` est bien le volume Windows : en WinPE, les lettres peuvent différer.

![DiskPart](../images/screenshots/diskpart-disque-master.png)

## Capturer
```bat
dism /Capture-Image /CaptureDir:C:\ /Name:win11 /ImageFile:M:\win11.wim
```

| Erreur | Cause | Correction |
|---|---|---|
| `87` – « l'option /image-file n'est pas reconnue » | Mauvais nom d'option | Écrire `/ImageFile` |

![DISM, erreur 87 puis capture](../images/screenshots/dism-capture-image.png)

## Vérifier un fichier WIM
```bat
dism /Get-WimInfo /WimFile:M:\win11.wim
```
Remplacez le chemin par le **vrai nom de fichier** (l'erreur `123` vient d'un `<fichier>` recopié tel quel).
