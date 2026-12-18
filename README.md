<p align="center">
  <img src="images/banner.png" alt="Déploiement de Windows 11 avec WDS" width="100%">
</p>

<h1 align="center">Déployer Windows 11 par le réseau avec WDS</h1>

<p align="center">
  Lab réseau : capturer un PC Windows 11 de référence, puis le déployer sur un PC physique en PXE.
</p>

<p align="center">
  <img alt="Windows Server" src="https://img.shields.io/badge/Windows%20Server-WDS-0078D4?logo=windows&logoColor=white">
  <img alt="VMware" src="https://img.shields.io/badge/VMware-Workstation-607078?logo=vmware&logoColor=white">
  <img alt="PXE" src="https://img.shields.io/badge/boot-PXE%20%2F%20UEFI-2F5496">
  <img alt="DISM" src="https://img.shields.io/badge/outil-DISM-5E5E5E">
  <img alt="PowerShell" src="https://img.shields.io/badge/PowerShell-scripts-5391FE?logo=powershell&logoColor=white">
  <img alt="Statut" src="https://img.shields.io/badge/statut-d%C3%A9ploiement%20r%C3%A9ussi-2EA44F">
</p>

> **English summary** – Home lab: I built a WDS (Windows Deployment Services) server in a VMware VM, customised a Windows 11 reference VM, generalised it with Sysprep, captured it with DISM and deployed the image over PXE to a physical ThinkPad through a switch. This repository documents the architecture, every error I hit and how I fixed it, plus the scripts I used.

---

## Sommaire

1. [Objectif](#objectif)
2. [Architecture](#architecture)
3. [Le parcours en 6 étapes](#le-parcours-en-6-étapes)
4. [Ce qui a coincé, et comment je l'ai corrigé](#ce-qui-a-coincé-et-comment-je-lai-corrigé)
5. [Résultat](#résultat)
6. [WDS en 2026 : ce qu'il faut savoir](#wds-en-2026--ce-quil-faut-savoir)
7. [Compétences mises en œuvre](#compétences-mises-en-œuvre)
8. [Structure du dépôt](#structure-du-dépôt)
9. [Scripts](#scripts)
10. [Pistes d'amélioration](#pistes-damélioration)

---

## Objectif

Déployer **sans clé USB** une image Windows 11 personnalisée (applications et fond d'écran) sur un PC physique : le PC démarre en réseau (PXE), récupère l'image sur le serveur WDS et s'installe seul.

Projet personnel réalisé dans le cadre de ma formation en systèmes et réseaux.

## Architecture

| Élément | Rôle |
|---|---|
| PC hôte (VMware Workstation) | Héberge les deux machines virtuelles |
| `SRV-WDS` (`192.168.8.250`) | Serveur WDS + DHCP |
| `PC-Client` (VM Windows 11) | Machine de référence à capturer |
| Switch | Relie l'hôte et le PC physique |
| ThinkPad (PC physique) | Cible du déploiement, démarre en PXE |

```mermaid
flowchart LR
  subgraph HOTE["PC hôte (VMware)"]
    WDS["SRV-WDS<br/>192.168.8.250<br/>WDS + DHCP"]
    REF["PC-Client<br/>Windows 11 de référence"]
  end
  SW(["Switch"])
  CIBLE["ThinkPad cible<br/>démarrage PXE"]
  WDS --- SW
  CIBLE --- SW
  REF -. "Sysprep + DISM → win11.wim" .-> WDS
```

Déroulé du démarrage PXE :

```mermaid
sequenceDiagram
  participant T as ThinkPad (PXE)
  participant D as DHCP
  participant W as WDS (TFTP)
  T->>D: Demande d'adresse
  D-->>T: IP + serveur de démarrage + wdsmgfw.efi
  T->>W: Téléchargement de wdsmgfw.efi
  W-->>T: boot.wim (WinPE Windows 10)
  T->>W: Authentification, choix de l'image
  W-->>T: Image win11 (copie sur le disque)
```

<p align="center">
  <img src="images/photos/maquette-wds-switch-thinkpad.jpg" alt="La maquette : serveur WDS, switch et ThinkPad" width="70%"><br>
  <em>La maquette : serveur WDS (portable HP), switch et ThinkPad cible</em>
</p>

## Le parcours en 6 étapes

### 1. Réseau : mettre les VM sur le vrai réseau
VMnet0 en mode **ponté sur la carte Ethernet physique** (et non « Automatique »), IP fixe sur le serveur, PXE en premier dans l'UEFI du ThinkPad.
[Détails](docs/01-reseau.md)

<p align="center"><img src="images/screenshots/vmware-pont-vmnet0.png" alt="Éditeur de réseau virtuel VMware" width="60%"></p>

### 2. Sysprep : généraliser la VM de référence
`sysprep /oobe /generalize /shutdown` après avoir terminé toutes les mises à jour.
[Détails](docs/02-sysprep.md)

<p align="center"><img src="images/screenshots/sysprep-erreur.png" alt="Erreur Sysprep" width="45%"></p>

### 3. Capture : DISM depuis WinPE
Démarrage de la VM sur l'ISO Windows 11, disque `Master` de 200 Go, puis `dism /Capture-Image`.
[Détails](docs/03-capture-dism.md)

<p align="center">
  <img src="images/screenshots/diskpart-disque-master.png" alt="DiskPart" width="38%">
  <img src="images/screenshots/dism-capture-image.png" alt="DISM Capture-Image" width="48%">
</p>

### 4. Import de l'image dans WDS
Le disque `Master` est attaché au serveur, puis `win11.wim` est ajouté au groupe d'images.
[Détails](docs/04-import-wds.md)

<p align="center"><img src="images/screenshots/wds-images-installation-en-ligne.png" alt="Images d'installation WDS" width="70%"></p>

### 5. Image de démarrage : Windows 10, pas Windows 11
Le `boot.wim` de Windows 11 est bloqué par WDS. Le `boot.wim` de **Windows 10** (10.0.19041) lance l'assistant et déploie l'image Windows 11.
[Détails](docs/05-image-demarrage.md)

<p align="center"><img src="images/photos/message-depreciation-wds.jpg" alt="Message de dépréciation du client WDS" width="55%"></p>

### 6. Déploiement sur le ThinkPad
PXE, authentification, choix de `win11`, choix du disque, installation.
[Détails](docs/06-deploiement.md)

<p align="center">
  <img src="images/photos/pxe-chargement-bootwim.jpg" alt="Chargement de boot.wim en PXE" width="48%">
  <img src="images/screenshots/wds-choix-systeme.png" alt="Choix du système dans WDS" width="38%">
</p>

## Ce qui a coincé, et comment je l'ai corrigé

| Symptôme | Cause | Correction |
|---|---|---|
| Sysprep : erreur `0x139F` | Mises à jour en attente de redémarrage | Terminer Windows Update, redémarrer, relancer |
| Écran noir « Start PXE over IPv4 » | Pont VMware sur la mauvaise carte, pas de réponse DHCP | VMnet0 sur la carte Ethernet Intel I219-LM |
| `PXE-E23` (erreur TFTP) | `wdsmgfw.efi` absent de `Boot\x64` | Copier depuis `C:\Windows\System32\RemInst\boot\x64` |
| « Client WDS partiellement déconseillé » | `boot.wim` de Windows 11 déprécié | Utiliser le `boot.wim` de Windows 10 |
| L'assistant de **capture** s'ouvre au lieu du déploiement | Image de démarrage créée comme image de capture | Ajouter le `boot.wim` tel quel, supprimer les images de capture |
| DISM : erreur 87 | Option `/Image-file` invalide | Écrire `/ImageFile` |
| DISM : erreur 123 | `<fichier>` recopié tel quel dans la commande | Utiliser le vrai nom (`win11.wim`) |
| Service `WDSServer` qui refuse de démarrer | À diagnostiquer | `wdsutil /Start-Server`, espace disque, ports DHCP, journaux |

<details>
<summary><b>Voir les erreurs en images</b></summary>

<p align="center">
  <img src="images/photos/pxe-e23-erreur-tftp.jpg" alt="PXE-E23" width="45%">
  <img src="images/photos/assistant-capture-lance-par-erreur.jpg" alt="Assistant de capture lancé par erreur" width="40%">
</p>
<p align="center">
  <img src="images/screenshots/sysprep-log-0x139f.png" alt="Log Sysprep" width="70%">
</p>
<p align="center">
  <img src="images/screenshots/wds-proprietes-image-demarrage.png" alt="Image de démarrage mal nommée" width="35%">
  <img src="images/screenshots/wds-image-demarrage-win11-hors-ligne.png" alt="boot.wim de Windows 11 hors ligne" width="55%">
</p>

Détail complet : [docs/depannage.md](docs/depannage.md)

</details>

## Résultat

L'image personnalisée est déployée sur le ThinkPad, qui démarre ensuite sous Windows 11.

<p align="center">
  <img src="images/photos/installation-demarrage-services.jpg" alt="Installation de Windows 11" width="30%">
  <img src="images/photos/windows11-ecran-verrouillage.jpg" alt="Écran de verrouillage Windows 11" width="45%">
</p>

## WDS en 2026 : ce qu'il faut savoir

- Le 21 septembre 2026, Microsoft a annoncé qu'il prévoit de **déprécier le rôle WDS** à partir de la prochaine version de Windows Server, y compris le démarrage PXE fourni par WDS.
- WDS reste pris en charge sur les versions actuelles, selon leur cycle de vie.
- Il est **déjà partiellement déprécié** : déployer Windows 11 de bout en bout avec le `boot.wim` du média d'installation est bloqué. C'est le message rencontré à l'étape 5.
- Les images de démarrage personnalisées, où WDS ne sert qu'au démarrage réseau, peuvent continuer à fonctionner.
- Alternatives citées : le répondeur PXE de Configuration Manager et Windows Autopilot.

Sources : [KB 5129631 (Microsoft)](https://support.microsoft.com/help/5129631) · [WDS boot.wim support (Microsoft Learn)](https://learn.microsoft.com/windows/deployment/wds-boot-support). Plus de détails : [docs/actualite-wds.md](docs/actualite-wds.md).

## Compétences mises en œuvre

- **Réseau** : mode ponté VMware, DHCP, démarrage PXE/TFTP, UEFI
- **Windows Server** : rôle WDS, images de démarrage et d'installation, groupes d'images
- **Déploiement d'images** : Sysprep, WinPE, DISM, format WIM
- **Diagnostic** : lecture de journaux (`setupact.log`), codes d'erreur PXE et DISM
- **Scripts** : PowerShell (vérifications et réparation), batch/DiskPart
- **Veille technique** : suivi de la dépréciation de WDS et de ses alternatives

## Structure du dépôt

```text
.
├── README.md
├── docs/
│   ├── 01-reseau.md
│   ├── 02-sysprep.md
│   ├── 03-capture-dism.md
│   ├── 04-import-wds.md
│   ├── 05-image-demarrage.md
│   ├── 06-deploiement.md
│   ├── depannage.md
│   └── actualite-wds.md
├── scripts/
│   ├── winpe/
│   │   ├── diskpart-master.txt
│   │   └── capture-image.cmd
│   └── powershell/
│       └── Check-WDS.ps1
└── images/
    ├── banner.png
    ├── photos/
    └── screenshots/
```

## Scripts

| Script | Usage |
|---|---|
| [`scripts/winpe/capture-image.cmd`](scripts/winpe/capture-image.cmd) | Prépare le disque `Master` et capture `C:\` en `win11.wim` depuis WinPE |
| [`scripts/powershell/Check-WDS.ps1`](scripts/powershell/Check-WDS.ps1) | Vérifie le service WDS, `wdsmgfw.efi`, les images de démarrage, l'espace disque et le DHCP. Option `-Repair` pour corriger |

> ⚠️ Vérifiez toujours le numéro de disque avec `list disk` avant d'exécuter DiskPart : `convert gpt` et `format` effacent le disque sélectionné.

## Pistes d'amélioration

- [ ] Fichier de réponses `unattend.xml` pour automatiser l'installation (et `CopyProfile` pour reprendre le profil personnalisé)
- [ ] Ajout des pilotes du ThinkPad dans l'image de démarrage et dans l'image déployée
- [ ] Tester une alternative à WDS (répondeur PXE de Configuration Manager, Autopilot)
- [ ] Mesurer le temps de déploiement et le comparer à une installation par clé USB

## Disponibilité

Je recherche un **stage en systèmes et réseaux à partir de mai 2027**. N'hésitez pas à ouvrir une *issue* pour toute remarque ou idée d'amélioration sur ce lab.
