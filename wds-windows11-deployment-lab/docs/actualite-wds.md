# WDS en 2026 : actualité et alternatives

[← Retour au README](../README.md)

## Ce que Microsoft a annoncé
- **21 septembre 2026** : Microsoft prévoit de déprécier le rôle serveur WDS à partir de la prochaine version de Windows Server, y compris le démarrage PXE fourni par WDS.
- WDS reste pris en charge sur les versions actuelles de Windows Server, selon leur cycle de vie.

## Ce qui est déjà limité
- Déployer Windows 11 de bout en bout avec le `boot.wim` du média d'installation est **bloqué** : c'est le message rencontré pendant le lab.
- Depuis avril 2026, le déploiement « mains libres » est désactivé par défaut.
- Les **images de démarrage personnalisées**, où WDS ne sert qu'au démarrage réseau, peuvent continuer à fonctionner.

## Alternatives citées
- Répondeur PXE de **Configuration Manager**
- **Windows Autopilot** pour les nouveaux appareils

## Ce que j'en retire
WDS reste un excellent terrain pour comprendre le PXE, la capture et le déploiement d'images. En production, il faut anticiper la migration vers une alternative.

## Sources
- Microsoft, [KB 5129631](https://support.microsoft.com/help/5129631) (21 septembre 2026)
- Microsoft Learn, [Windows Deployment Services (WDS) boot.wim support](https://learn.microsoft.com/windows/deployment/wds-boot-support)
