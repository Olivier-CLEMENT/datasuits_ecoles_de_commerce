# Documentation technique – API Parcoursup

## 1. Présentation

Cette API a été développée avec **FastAPI** et permet de mettre à disposition les données relatives aux candidatures dans les écoles de commerce post-bac.

Elle interroge la base de données MySQL `parcoursup_analyse` afin d'exposer les données et les indicateurs calculés pour les sessions 2023, 2024 et 2025.

L'API fonctionne en lecture seule : elle permet de consulter les données sans pouvoir les modifier.

## 2. Architecture technique

L'API repose sur les composants suivants :

| Fichier | Rôle |
|---|---|
| `main.py` | Définition des routes et des requêtes SQL |
| `base.py` | Connexion à MySQL et exécution des requêtes en lecture |
| `serveur.py` | Démarrage et arrêt du serveur API |
| `.env` | Stockage des paramètres de connexion et de la clé API |

Technologies utilisées :
- Python
- FastAPI
- Uvicorn
- SQLAlchemy
- PyMySQL
- MySQL

## 3. Routes disponibles

L'API propose les routes suivantes pour consulter les établissements, les volumes de candidatures et les indicateurs du projet.

| Méthode | Route | Fonction |
|---|---|---|
| GET | `/` | Vérification du fonctionnement de l'API |
| GET | `/etablissements` | Liste des codes UAI des établissements |
| GET | `/etablissements/{code}` | Consultation d'un établissement à partir de son code UAI |
| GET | `/candidatures` | Consultation des volumes de candidatures par établissement et par session |
| GET | `/kpi1` | Évolution globale des candidatures |
| GET | `/kpi2` | Évolution des candidatures par établissement |
| GET | `/kpi3` | Concentration des candidatures sur les 20 % d'établissements les plus demandés |
| GET | `/documentation` | Consultation du présent fichier README |

### Paramètres de filtrage

Les routes `/candidatures` et `/kpi2` acceptent deux paramètres facultatifs :

- `session` : filtre sur une année de session (2023, 2024 ou 2025).
- `cod_uai` : filtre sur le code UAI d'un établissement.

Ces paramètres peuvent être utilisés séparément ou simultanément. En l'absence de filtre, l'API retourne l'ensemble des données disponibles.

### Exemples d'utilisation

| Route | Exemple | Résultat attendu |
|---|---|---|
| `/etablissements` | `/etablissements` | Liste des 115 codes UAI |
| `/etablissements/{code}` | `/etablissements/0694373D` | Informations sur l'établissement |
| `/candidatures` | `/candidatures?session=2025` | 115 volumes de candidatures |
| `/candidatures` | `/candidatures?cod_uai=0694373D` | Volumes de candidatures de cet établissement |
| `/kpi1` | `/kpi1` | Évolution globale sur les trois sessions |
| `/kpi2` | `/kpi2?session=2025` | Évolution par établissement pour 2025 |
| `/kpi2` | `/kpi2?session=2025&cod_uai=0694373D` | Évolution d'un établissement pour 2025 |
| `/kpi3` | `/kpi3` | Concentration des candidatures sur les trois sessions |

Toutes les routes sont accessibles en méthode GET et retournent les résultats au format JSON, à l'exception de `/documentation`, qui retourne le contenu du README au format texte.

## 4. Sécurité

L'accès aux routes est protégé par une clé API transmise dans l'en-tête HTTP `X-API-Key`.

Un compte MySQL spécifique, nommé `analyste`, est utilisé pour les connexions de l'API.

Ce compte dispose uniquement de droits de lecture (`SELECT`) sur la base `parcoursup_analyse`.

Les paramètres sensibles (mots de passe et clé API) sont stockés dans un fichier `.env` qui ne doit pas être partagé ni intégré au dépôt du projet.

## 5. Démarrage de l'API

### Prérequis

Avant de démarrer l'API, vérifier que :

- Le service MySQL Server est démarré.
- La base de données `parcoursup_analyse` est disponible.
- Le fichier `.env`, situé à la racine du projet, contient les paramètres de connexion MySQL et la clé API.
- Les dépendances Python nécessaires sont installées.

### Lancement depuis Jupyter

Depuis le notebook `09_api.ipynb`, exécuter les cellules nécessaires à l'initialisation, puis lancer le serveur :

```python
from serveur import demarrer

demarrer()
```

Le serveur démarre en arrière-plan sur le port 8000.

Un message confirme le démarrage et indique l'adresse d'accès.

### Accès à l'API

L'API est accessible localement à l'adresse :

`http://127.0.0.1:8000`

La documentation interactive Swagger est disponible à l'adresse :

`http://127.0.0.1:8000/docs`

Pour tester les routes, renseigner la clé API dans l'en-tête `X-API-Key` à l'aide du bouton **Authorize** de Swagger.

### Arrêt de l'API

Pour arrêter le serveur depuis Jupyter :

```python
from serveur import arreter

arreter()
```

L'arrêt de l'API ne nécessite pas l'arrêt du service MySQL Server.

## 6. Documentation interactive

FastAPI génère automatiquement une documentation interactive à partir du code.

- Swagger UI : `http://127.0.0.1:8000/docs`
- ReDoc : `http://127.0.0.1:8000/redoc`
- Schéma OpenAPI : `http://127.0.0.1:8000/openapi.json`

Swagger UI permet de consulter les routes, de renseigner la clé API et d'exécuter des requêtes de test.

## 7. Tests réalisés

Les tests ont été effectués à l'aide de Swagger UI (`/docs`), après authentification par clé API.

### Vérification des routes

| Route | Test effectué | Résultat |
|---|---|---|
| `/` | Vérification de l'accès à l'API | Accueil retourné (HTTP 200) |
| `/etablissements` | Consultation de la liste des établissements | 115 codes UAI retournés (HTTP 200) |
| `/etablissements/{code}` | Recherche d'un établissement par son code UAI | Établissement identifié (HTTP 200) |
| `/candidatures` | Consultation sans filtre | 345 enregistrements retournés (HTTP 200) |
| `/candidatures` | Filtrage sur la session 2025 | 115 enregistrements retournés (HTTP 200) |
| `/kpi1` | Consultation de l'évolution globale | 3 résultats retournés (HTTP 200) |
| `/kpi2` | Consultation sans filtre | 345 résultats retournés (HTTP 200) |
| `/kpi2` | Filtrage sur la session 2025 et un code UAI | Résultat correspondant à l'établissement (HTTP 200) |
| `/kpi3` | Consultation de la concentration des candidatures | 3 résultats retournés (HTTP 200) |
| `/documentation` | Consultation de la documentation | Texte retourné (HTTP 200) |

### Vérification des résultats

Les résultats obtenus via l'API ont été comparés :

- aux données stockées dans la base MySQL ;
- aux indicateurs calculés précédemment avec Python ;
- aux résultats des requêtes SQL du notebook `08_requetes.ipynb`.

Les volumes et les indicateurs restitués sont concordants.

### Conclusion

Les tests réalisés confirment le bon fonctionnement des routes de l'API, la connexion à la base MySQL et la restitution des données et des trois indicateurs au format JSON.

L'accès aux routes est protégé par une clé API et la connexion à MySQL utilise un compte disposant uniquement de droits de lecture.