# Étape 1 – Réseau

[← Retour au README](../README.md) · [Étape suivante : Sysprep →](02-sysprep.md)

## Objectif
Faire en sorte que le ThinkPad, branché sur le switch, puisse joindre le serveur WDS qui tourne dans une VM.

## Ce qui a été fait
1. **VMware** : `Modifier > Éditeur de réseau virtuel`, puis `VMnet0` en mode **Ponté** lié à la carte Ethernet physique (Intel I219-LM). Le mode « Automatique » avait choisi la mauvaise carte.
2. Cartes réseau des VM en mode **Ponté** (pas NAT).
3. `SRV-WDS` : IP fixe `192.168.8.250`, DHCP actif.
4. **ThinkPad** : démarrage réseau (PXE) activé et placé en premier dans l'ordre de démarrage UEFI.

![Éditeur de réseau virtuel](../images/screenshots/vmware-pont-vmnet0.png)

![UEFI du ThinkPad](../images/photos/uefi-ordre-demarrage-pxe.jpg)

## À retenir
- Le PXE ne passe pas en NAT : la VM doit être sur le même réseau que le switch.
- Le pont se fait sur la carte **Ethernet**, pas sur le Wi-Fi.
- Test rapide : si un autre appareil branché sur le switch n'obtient pas d'IP en `192.168.8.x`, le problème est le pont ou le DHCP, pas WDS.
