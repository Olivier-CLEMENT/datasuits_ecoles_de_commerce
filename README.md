# Analyse des candidatures dans les écoles de commerce post-bac

**Recul global ou polarisation du marché ?**

## 1. Le problème

### Contexte

Le marché des écoles de commerce post-bac connaît une évolution des comportements des candidats, dans un contexte de concurrence accrue entre établissements et de multiplication des formations proposées sur Parcoursup.

L'objectif de ce projet est de déterminer si l'évolution des candidatures traduit un recul global de l'attractivité de ces formations ou si elle masque une polarisation croissante entre établissements attractifs et établissements en difficulté.

### Question centrale

Comment analyser l'évolution des candidatures dans les écoles de commerce post-bac pour déterminer si le recul est global ou s'il traduit une polarisation croissante entre établissements attractifs et établissements en difficulté ?

### Utilisateur et décision

Le décideur ciblé est un directeur du développement ou de la stratégie d'un groupe d'écoles de commerce, ou un responsable d'un organisme de conseil spécialisé dans l'enseignement supérieur.

Les analyses doivent lui permettre de :
- Identifier les établissements qui gagnent ou perdent en attractivité.
- Repérer les écoles dont la situation se dégrade.
- Comprendre la répartition des candidatures entre les établissements.
- Adapter les stratégies de recrutement, de communication et de développement.

## 2. Les données

L'étude repose sur les données ouvertes de Parcoursup pour les sessions 2023, 2024 et 2025.

| Source | Type | Contribution au projet |
|---|---|---|
| Parcoursup – Ministère de l'Enseignement supérieur | Open Data | Données statistiques par formation et établissement permettant de mesurer les volumes de candidatures et leur évolution. |
| Cartographie des formations Parcoursup | Open Data | Identification des établissements et des formations, caractéristiques et codes UAI. Permet de sélectionner les écoles de commerce et de constituer le panel. |

**Périmètre de l'étude :**
- Trois sessions : 2023, 2024 et 2025.
- Un panel constant de 115 établissements identifiés par leur code UAI.
- Une comparaison réalisée à périmètre constant afin de rendre les évolutions comparables d'une année à l'autre.

## 3. Organisation du dépôt

Le projet est organisé de la manière suivante :

- `data/raw/` : données brutes récupérées auprès des sources, conservées sans modification.
- `data/processed/` : données nettoyées et préparées pour l'analyse.
- `data/aggregated/` : données agrégées et fichiers contenant les trois KPI.
- `notebooks/` : notebooks Jupyter de collecte, préparation, agrégation, stockage et analyse.
- `scripts/` : scripts Python permettant notamment l'automatisation du pipeline.
- `sql/` : requêtes SQL et contrôles de la base.
- `api/` : code source et documentation de l'API FastAPI.
- `dashboard/` : rapport Power BI et captures d'écran.
- `docs/` : fiche projet et documents associés.

## 4. Réalisation du projet selon les 7 étapes DataSuits

### Étape 1 – Sources

Identification des sources de données ouvertes :
- Données Parcoursup 2023, 2024 et 2025.
- Cartographie des formations Parcoursup.

### Étape 2 – Collecte

Développement de scripts Python permettant de récupérer automatiquement les données depuis les sources identifiées et de conserver les fichiers bruts.

### Étape 3 – Nettoyage

Préparation et fiabilisation des données :
- Harmonisation des structures et des colonnes.
- Traitement des doublons et des valeurs manquantes.
- Identification des écoles de commerce post-bac.
- Constitution d'un panel constant de 115 établissements sur les trois années.

### Étape 4 – Agrégation

Construction des trois indicateurs clés de performance (KPI) :

**KPI 1 – Évolution globale des candidatures**

Mesure de l'évolution annuelle du volume total de candidatures sur le panel.

**KPI 2 – Évolution des candidatures par établissement**

Analyse de l'évolution des volumes de candidatures pour chacun des 115 établissements, d'une année à l'autre.

**KPI 3 – Concentration des candidatures sur les 20 % d'établissements les plus demandés**

Mesure de la part du volume total de candidatures captée par les 20 % d'établissements ayant reçu le plus de candidatures.

### Étape 5 – Stockage

Création d'une base de données relationnelle MySQL locale.

Chargement des données préparées et des trois tables de KPI :
- `ec_formations`
- `ec_panel_uai`
- `cartographie_formations`
- `kpi1_global`
- `kpi2_etablissements`
- `kpi3_concentration`

Les données sont accessibles pour interrogation à l'aide de requêtes SQL, notamment depuis MySQL Workbench.

### Étape 6 – API

Développement d'une API avec Python et FastAPI afin de mettre à disposition les données et les indicateurs calculés.

L'API propose notamment :
- La consultation des établissements du panel.
- L'accès aux candidatures par établissement et par année.
- La consultation des trois KPI.
- Des filtres permettant de sélectionner une année ou un établissement.
- Une documentation interactive accessible avec Swagger.

L'accès aux routes est protégé par une clé API.

### Étape 7 – Exploitation

Réalisation d'un tableau de bord Power BI présentant les trois indicateurs.

Le tableau de bord permet de visualiser :
- L'évolution globale des candidatures entre 2023 et 2025.
- Le classement des 20 établissements les plus demandés en 2025.
- La concentration des candidatures sur les 20 % d'établissements les plus demandés.

Les résultats permettent de comparer les évolutions globales et individuelles et d'étudier la concentration de la demande.

## 5. Principaux résultats

### KPI 1 – Évolution globale

| Année | Volume de candidatures | Évolution annuelle |
|---|---:|---:|
| 2023 | 333 704 | — |
| 2024 | 381 830 | +14,42 % |
| 2025 | 376 538 | -1,39 % |

Le volume global progresse nettement en 2024, puis recule légèrement en 2025.

### KPI 2 – Évolution par établissement

L'analyse porte sur les 115 établissements du panel constant, soit 345 observations (115 établissements sur trois années).

Elle permet d'identifier les établissements dont le volume de candidatures augmente ou diminue et de comparer leurs trajectoires.

### KPI 3 – Concentration des candidatures

| Année | Nombre d'établissements dans le Top 20 % | Part des candidatures |
|---|---:|---:|
| 2023 | 23 | 69,26 % |
| 2024 | 23 | 66,61 % |
| 2025 | 23 | 67,46 % |

Les 23 établissements les plus demandés concentrent environ les deux tiers des candidatures sur chacune des trois années.

La concentration diminue entre 2023 et 2024, puis remonte légèrement en 2025.

## 6. Technologies et compétences mobilisées

| Technologie | Utilisation |
|---|---|
| Python | Collecte automatique, préparation, nettoyage et agrégation des données. |
| Pandas | Manipulation et traitement des jeux de données. |
| SQL | Interrogation et analyse des données. |
| MySQL / MySQL Workbench | Stockage relationnel et vérification des données. |
| FastAPI | Développement et exposition des données via une API. |
| Swagger | Documentation et tests des routes de l'API. |
| Power BI | Visualisation des indicateurs et réalisation du tableau de bord. |
| Jupyter Notebook | Développement, exécution et documentation des différentes étapes. |

## 7. État d'avancement

Les sept étapes de la démarche DataSuits ont été réalisées :

- [x] Sources identifiées.
- [x] Collecte automatisée des données.
- [x] Nettoyage et constitution du panel.
- [x] Agrégation et calcul des trois KPI.
- [x] Stockage dans une base MySQL.
- [x] Développement et tests de l'API.
- [x] Exploitation des résultats dans Power BI.

---

**Formation Data Analyst & IA – DataSuits**