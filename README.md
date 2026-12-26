# ETHERSHIELD

## Ethereum Smart Contract Security & Exploitation Lab

**Projet pédagogique de Blockchain et Cybersécurité**

EtherShield est un laboratoire pratique consacré à l'identification, à l'exploitation contrôlée et à la correction des vulnérabilités des smart contracts développés sur Ethereum avec Solidity.

Le projet permet de comparer des contrats vulnérables avec leurs versions sécurisées, à travers des scénarios d'attaque reproduits dans un environnement local.

## Objectifs

- Comprendre les principales vulnérabilités des smart contracts.
- Reproduire des scénarios d'exploitation dans un environnement contrôlé.
- Identifier les failles à l'aide de tests et d'outils d'analyse statique.
- Implémenter des mécanismes de protection.
- Vérifier les corrections avec des tests automatisés.

## Modules de sécurité

| Module | Vulnérabilité étudiée |
|---|---|
| 1. Reentrancy | Réentrance et appels externes |
| 2. Access Control | Contrôle d'accès insuffisant |
| 3. Tx.Origin | Mauvaise utilisation de `tx.origin` |
| 4. Signature Replay | Réutilisation de signatures |
| 5. Front-running / MEV | Manipulation de l'ordre des transactions |
| 6. Denial of Service | Blocage du fonctionnement du contrat |

Chaque module étudie les risques et les mécanismes de protection correspondants.

## Technologies et outils

- **Solidity 0.8.39** : développement des smart contracts.
- **Foundry / Forge** : compilation et tests automatisés.
- **Slither 0.11.6** : analyse statique de sécurité.
- **Kali Linux** : environnement de laboratoire.
- **Git / GitHub** : gestion du code source.

## Résultats des tests

Dernière exécution de `forge test` :

- 13 suites de tests.
- 26 tests réussis.
- 0 test échoué.
- 0 test ignoré.

## Analyse statique

L'analyse de sécurité est réalisée avec Slither :

```bash
slither . --json slither-report.json
```

Derniers résultats enregistrés :

- 14 contrats analysés.
- 102 détecteurs utilisés.
- 20 résultats signalés.

Les résultats comprennent des alertes attendues dans les contrats volontairement vulnérables ainsi que des avertissements nécessitant une analyse manuelle.

Le rapport JSON est disponible dans `slither-report.json`.

## Installation

Cloner le dépôt :

```bash
git clone https://github.com/Assitankimbiry/EtherShield.git
cd EtherShield
```

Installer les dépendances :

```bash
forge install
```

## Utilisation

Compiler les contrats :

```bash
forge build
```

Exécuter les tests :

```bash
forge test
```

Analyser les contrats :

```bash
slither .
```

Générer le rapport JSON :

```bash
slither . --json slither-report.json
```

## Structure du projet

```text
EtherShield/
├── src/                 # Smart contracts
├── test/                # Tests et scénarios d'exploitation
├── script/              # Scripts Foundry
├── foundry.toml         # Configuration Foundry
├── slither-report.json  # Rapport d'analyse Slither
└── README.md            # Documentation du projet
```

## Environnement de sécurité

Les scénarios d'exploitation sont réalisés exclusivement dans un environnement de laboratoire contrôlé.

Les contrats vulnérables sont volontairement conçus à des fins pédagogiques. Ils ne doivent pas être utilisés en production.

## Auteurs

Projet réalisé dans le cadre d'un travail académique en Blockchain et Cybersécurité à TEK-UP University.

## Licence

MIT
