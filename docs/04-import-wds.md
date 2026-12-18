# Étape 4 – Importer l'image dans WDS

[← Retour au README](../README.md) · [← Capture DISM](03-capture-dism.md) · [Image de démarrage →](05-image-demarrage.md)

## Méthode
1. Éteindre la VM de référence, détacher le disque `Master` et l'attacher à `SRV-WDS`.
2. Dans la **Gestion des disques** du serveur, mettre le disque **En ligne** et noter sa lettre.
3. Console WDS : `Images d'installation`, clic droit sur le groupe d'images, **Ajouter une image d'installation**, puis `win11.wim`.

![Assistant Ajout d'images](../images/screenshots/wds-ajout-image.png)

## Résultat
L'image `win11` (40 075 Mo décompressés) est **En ligne**, à côté des trois images de l'ISO.

![Images d'installation](../images/screenshots/wds-images-installation-en-ligne.png)

Les images de l'ISO peuvent apparaître **Hors ligne** : cela n'empêche pas d'utiliser `win11`.

![Images hors ligne](../images/screenshots/wds-images-installation-hors-ligne.png)

## Bon à savoir
Les `.wim` du serveur WDS sont de petits fichiers de description : les données sont stockées une seule fois dans `res.rwm`. Une taille proche de 0 n'est pas une erreur.
