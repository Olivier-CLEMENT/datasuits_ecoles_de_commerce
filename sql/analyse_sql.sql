USE parcoursup_analyse;
-- Vérification du chargement en base:
SELECT 'ec_formations' AS table_name, COUNT(*) AS nb_lignes
FROM ec_formations
UNION ALL
SELECT 'ec_panel_uai', COUNT(*)
FROM ec_panel_uai
UNION ALL
SELECT 'cartographie_formations', COUNT(*)
FROM cartographie_formations
UNION ALL
SELECT 'kpi1_global', COUNT(*)
FROM kpi1_global
UNION ALL
SELECT 'kpi2_etablissements', COUNT(*)
FROM kpi2_etablissements
UNION ALL
SELECT 'kpi3_concentration', COUNT(*)
FROM kpi3_concentration;



-- Vérifier les résultats du KPI 1
SELECT *
FROM kpi1_global
ORDER BY session;

-- Vérifier les résultats du KPI 3
SELECT *
FROM kpi3_concentration
ORDER BY session;

-- 1. Vérifier le nombre de lignes
SELECT COUNT(*) AS nombre_formations
FROM ec_formations;

SELECT COUNT(*) AS nombre_etablissements_panel
FROM ec_panel_uai;

-- 2. Vérifier la répartition annuelle
SELECT
    session,
    COUNT(*) AS nombre_formations,
    COUNT(DISTINCT cod_uai) AS nombre_etablissements,
    SUM(voe_tot) AS volume_candidatures
FROM ec_formations
GROUP BY session
ORDER BY session;

-- 3. Vérifier le panel constant
SELECT
    COUNT(*) AS nombre_etablissements
FROM ec_panel_uai;

-- 1. Recalculer les effectifs volume_candidature par année

USE parcoursup_analyse;

SELECT
    f.session,
    COUNT(DISTINCT f.cod_uai) AS nombre_etablissements,
    SUM(f.voe_tot) AS volume_candidature
FROM ec_formations f
INNER JOIN ec_panel_uai p
    ON f.cod_uai = p.cod_uai
GROUP BY f.session
ORDER BY f.session;

-- 1. Calculer l'évolution annuelle avec SQL Méthode LAG

WITH volumes_annuels AS (
    SELECT
        f.session,
        SUM(f.voe_tot) AS volume_candidature
    FROM ec_formations f
    INNER JOIN ec_panel_uai p
        ON f.cod_uai = p.cod_uai
    GROUP BY f.session
),
evolutions AS (
    SELECT
        session,
        volume_candidature,
        LAG(volume_candidature) OVER (
            ORDER BY session
        ) AS total_annee_precedente
    FROM volumes_annuels
)
SELECT
    session,
    volume_candidature,
    total_annee_precedente,
    ROUND(
        (volume_candidature / total_annee_precedente - 1) * 100,
        2
    ) AS evolution_pct
FROM evolutions
ORDER BY session;

-- 1. Calculer l'évolution annuelle avec SQL ma méthode
SELECT
    actuel.session,
    actuel.volume_candidature,
    precedent.volume_candidature AS total_annee_precedente,
    ROUND(
        (actuel.volume_candidature - precedent.volume_candidature)
        / precedent.volume_candidature * 100,
        2
    ) AS evolution_pct
FROM
    (
        SELECT
            f.session,
            SUM(f.voe_tot) AS volume_candidature
        FROM ec_formations f
        INNER JOIN ec_panel_uai p
            ON f.cod_uai = p.cod_uai
        GROUP BY f.session
    ) actuel
LEFT JOIN
    (
        SELECT
            f.session,
            SUM(f.voe_tot) AS volume_candidature
        FROM ec_formations f
        INNER JOIN ec_panel_uai p
            ON f.cod_uai = p.cod_uai
        GROUP BY f.session
    ) precedent
    ON precedent.session = actuel.session - 1
ORDER BY actuel.session;

-- Comparer 2 années entre elles  
SELECT
    actuel.session,
    actuel.volume_candidature,
    precedent.volume_candidature AS total_annee_precedente
FROM
    (
        SELECT
            f.session,
            SUM(f.voe_tot) AS volume_candidature
        FROM ec_formations f
        INNER JOIN ec_panel_uai p
            ON f.cod_uai = p.cod_uai
        GROUP BY f.session
    ) AS actuel
LEFT JOIN
    (
        SELECT
            f.session,
            SUM(f.voe_tot) AS volume_candidature
        FROM ec_formations f
        INNER JOIN ec_panel_uai p
            ON f.cod_uai = p.cod_uai
        GROUP BY f.session
    ) AS precedent
    ON precedent.session = actuel.session - 1
ORDER BY actuel.session;

-- Comparer 2 années entre elles avec ajout du pourcentage d'évolution
SELECT
    actuel.session,
    actuel.volume_candidature,
    precedent.volume_candidature AS total_annee_precedente,
    ROUND(
        (actuel.volume_candidature - precedent.volume_candidature)
        / precedent.volume_candidature * 100,
        2
    ) AS evolution_pct
FROM
    (
        SELECT
            f.session,
            SUM(f.voe_tot) AS volume_candidature
        FROM ec_formations f
        INNER JOIN ec_panel_uai p
            ON f.cod_uai = p.cod_uai
        GROUP BY f.session
    ) AS actuel
LEFT JOIN
    (
        SELECT
            f.session,
            SUM(f.voe_tot) AS volume_candidature
        FROM ec_formations f
        INNER JOIN ec_panel_uai p
            ON f.cod_uai = p.cod_uai
        GROUP BY f.session
    ) AS precedent
    ON precedent.session = actuel.session - 1
ORDER BY actuel.session;

-- Passons au KPI 2 – Évolution des effectifs candidats par établissement.
-- L'objectif est de retrouver les résultats calculés précédemment avec Pandas, mais cette fois en SQL.
-- 1. Calculer les effectifs par établissement et par année
SELECT
    f.session,
    f.cod_uai,
    MAX(f.g_ea_lib_vx) AS nom_etablissement,
    COUNT(DISTINCT f.cod_aff_form) AS nombre_formations,
    SUM(f.voe_tot) AS volume_candidature
FROM ec_formations f
INNER JOIN ec_panel_uai p
    ON f.cod_uai = p.cod_uai
GROUP BY
    f.session,
    f.cod_uai
ORDER BY
    f.session,
    volume_candidature DESC;
    
-- 1. Comparer les trois années dans une seule ligne par établissement
SELECT
    f.cod_uai,
    MAX(CASE
        WHEN f.session = 2025 THEN f.g_ea_lib_vx
    END) AS nom_etablissement,
    SUM(CASE
        WHEN f.session = 2023 THEN f.voe_tot ELSE 0
    END) AS volume_candidature_2023,
    SUM(CASE
        WHEN f.session = 2024 THEN f.voe_tot ELSE 0
    END) AS volume_candidature_2024,
    SUM(CASE
        WHEN f.session = 2025 THEN f.voe_tot ELSE 0
    END) AS volume_candidature_2025
FROM ec_formations f
INNER JOIN ec_panel_uai p
    ON f.cod_uai = p.cod_uai
GROUP BY f.cod_uai
ORDER BY volume_candidature_2025 DESC;

-- Calculer les évolutions par établissement
-- Nous allons reprendre notre requête précédente comme sous-requête, puis calculer les pourcentages dans le SELECT principal.
SELECT
    base.cod_uai,
    base.nom_etablissement,
    base.volume_candidature_2023,
    base.volume_candidature_2024,
    base.volume_candidatures_2025,
    ROUND(
        (base.volume_candidature_2024 - base.volume_candidature_2023)
        / NULLIF(base.volume_candidature_2023, 0) * 100,
        2
    ) AS evolution_2023_2024,
    ROUND(
        (base.volume_candidature_2025 - base.volume_candidature_2024)
        / NULLIF(base.volume_candidature_2024, 0) * 100,
        2
    ) AS evolution_2024_2025,
    ROUND(
        (base.volume_candidature_2025 - base.volume_candidature_2023)
        / NULLIF(base.volume_candidature_2023, 0) * 100,
        2
    ) AS evolution_2023_2025
FROM
(
    SELECT
        f.cod_uai,
        MAX(CASE
            WHEN f.session = 2025 THEN f.g_ea_lib_vx
        END) AS nom_etablissement,
        SUM(CASE
            WHEN f.session = 2023 THEN f.voe_tot ELSE 0
        END) AS volume_candidature_2023,
        SUM(CASE
            WHEN f.session = 2024 THEN f.voe_tot ELSE 0
        END) AS volume_candidature_2024,
        SUM(CASE
            WHEN f.session = 2025 THEN f.voe_tot ELSE 0
        END) AS volume_candidature_2025
    FROM ec_formations f
    INNER JOIN ec_panel_uai p
        ON f.cod_uai = p.cod_uai
    GROUP BY f.cod_uai
) AS base
ORDER BY evolution_2023_2025 DESC;

/*
Étape suivante : compter les établissements en hausse et en baisse
Nous allons maintenant reproduire en SQL la synthèse que nous avions obtenue avec Python :
- 51 établissements en hausse ;
- 64 établissements en baisse ;
- 0 établissement stable.
*/
SELECT
    COUNT(*) AS nombre_etablissements,
    SUM(CASE
        WHEN volume_candidature_2025 > volume_candidature_2023 THEN 1
        ELSE 0
    END) AS etablissements_en_hausse,
    SUM(CASE
        WHEN volume_candidature_2025 < volume_candidature_2023 THEN 1
        ELSE 0
    END) AS etablissements_en_baisse,
    SUM(CASE
        WHEN volume_candidature_2025 = volume_candidature_2023 THEN 1
        ELSE 0
    END) AS etablissements_stables
FROM (
    SELECT
        f.cod_uai,
        SUM(CASE
            WHEN f.session = 2023 THEN f.voe_tot
            ELSE 0
        END) AS volume_candidature_2023,
        SUM(CASE
            WHEN f.session = 2025 THEN f.voe_tot
            ELSE 0
        END) AS volume_candidature_2025
    FROM ec_formations f
    INNER JOIN ec_panel_uai p
        ON f.cod_uai = p.cod_uai
    GROUP BY f.cod_uai
) AS base;

/*
Étape suivante : reproduire le KPI 3 en SQL
Nous allons calculer la concentration des effectifs candidats sur les 20 % d'établissements les plus demandés.
Sur notre panel de 115 établissements, cela représente 23 établissements par année.
*/
SELECT
    base.cod_uai,
    base.nom_etablissement,
    base.volume_candidature
FROM (
    SELECT
        f.cod_uai,
        MAX(f.g_ea_lib_vx) AS nom_etablissement,
        SUM(f.voe_tot) AS volume_candidature
    FROM ec_formations f
    INNER JOIN ec_panel_uai p
        ON f.cod_uai = p.cod_uai
    WHERE f.session = 2023
    GROUP BY f.cod_uai
) AS base
ORDER BY base.volume_candidature DESC
LIMIT 23;

/*
C'est exactement le résultat obtenu précédemment avec Python.
1. Vérifions le total directement en SQL
Nous allons utiliser notre classement comme sous-requête et additionner les 23 premières lignes.
*/
SELECT
    SUM(top20.volume_candidature) AS total_voeux_top20
FROM (
    SELECT
        f.cod_uai,
        SUM(f.voe_tot) AS volume_candidature
    FROM ec_formations f
    INNER JOIN ec_panel_uai p
        ON f.cod_uai = p.cod_uai
    WHERE f.session = 2023
    GROUP BY f.cod_uai
    ORDER BY volume_candidature DESC
    LIMIT 23
) AS top20;

-- Passons à 2024
-- Nous allons reprendre exactement la même requête, en changeant simplement l'année.
SELECT
    SUM(top20.volume_candidature) AS total_voeux_top20
FROM (
    SELECT
        f.cod_uai,
        SUM(f.voe_tot) AS volume_candidature
    FROM ec_formations f
    INNER JOIN ec_panel_uai p
        ON f.cod_uai = p.cod_uai
    WHERE f.session = 2024
    GROUP BY f.cod_uai
    ORDER BY volume_candidature DESC
    LIMIT 23
) AS top20;

-- 2025
SELECT
    SUM(top20.volume_candidature) AS total_voeux_top20
FROM (
    SELECT
        f.cod_uai,
        SUM(f.voe_tot) AS volume_candidature
    FROM ec_formations f
    INNER JOIN ec_panel_uai p
        ON f.cod_uai = p.cod_uai
    WHERE f.session = 2025
    GROUP BY f.cod_uai
    ORDER BY volume_candidature DESC
    LIMIT 23
) AS top20kpi3_concentrationtop20_etablissements;

/*
Pour calculer le coefficient de Gini dans MySQL, 3 requêtes SQL, en utilisant uniquement des instructions classiques
Nous utiliserons une méthode fondée sur les écarts entre les établissements.
Les trois requêtes
Requête	Objectif	Instructions utilisées
1	Calculer le total des effectifs candidats par établissement et par année	SELECT, SUM, GROUP BY
2	Comparer les effectifs de chaque établissement avec ceux des autres établissements	INNER JOIN, ABS, SUM
3	Calculer le coefficient de Gini pour chaque année	SELECT, SUM, division
*/

SHOW TABLES;

/* Vérification après pipeline.py */
USE parcoursup_analyse;

SELECT COUNT(*) FROM ec_formations;
SELECT COUNT(*) FROM ec_panel_uai;
SELECT COUNT(*) FROM cartographie_formations;

SELECT * FROM kpi1_global;
SELECT * FROM kpi2_etablissements;
SELECT * FROM kpi3_concentration;
SELECT * FROM top20_etablissements; -- Inutilisée pour le moment

DESCRIBE ec_panel_uai;
DESCRIBE kpi1_global;
DESCRIBE kpi2_etablissements;
DESCRIBE kpi3_concentration;



/* ===================================== */
USE parcoursup_analyse;

SELECT
    session,
    SUM(voe_tot) AS volume_total_candidatures
FROM ec_panel_uai
GROUP BY session
ORDER BY session;

-- 1. Calculer l'évolution annuelle avec SQL (ma méthode)
SELECT
    actuel.session,
    actuel.volume_candidature,
    precedent.volume_candidature AS total_annee_precedente,
    ROUND(
        (actuel.volume_candidature - precedent.volume_candidature)
        / precedent.volume_candidature * 100,
        2
    ) AS evolution_pct
FROM
    (
        SELECT
            session,
            SUM(voe_tot) AS volume_candidature
        FROM ec_panel_uai
        GROUP BY session
    ) actuel
LEFT JOIN
    (
        SELECT
            session,
            SUM(voe_tot) AS volume_candidature
        FROM ec_panel_uai
        GROUP BY session
    ) precedent
    ON precedent.session = actuel.session - 1
ORDER BY actuel.session;

-- KPI2 evolution par etb
SELECT
    actuel.session,
    actuel.cod_uai,
    actuel.nom_etablissement,
    actuel.voe_tot AS volume_candidatures,
    precedent.voe_tot AS volume_annee_precedente,
    ROUND(
        (actuel.voe_tot - precedent.voe_tot)
        / precedent.voe_tot * 100,
        2
    ) AS evolution_pct
FROM ec_panel_uai actuel
LEFT JOIN ec_panel_uai precedent
    ON precedent.cod_uai = actuel.cod_uai
    AND CAST(precedent.session AS UNSIGNED)
        = CAST(actuel.session AS UNSIGNED) - 1
ORDER BY
    actuel.cod_uai,
    actuel.session;

-- KPI3
WITH classement AS (
    SELECT
        session,
        cod_uai,
        voe_tot,
        ROW_NUMBER() OVER (
            PARTITION BY session
            ORDER BY voe_tot DESC, cod_uai
        ) AS rang,
        COUNT(*) OVER (
            PARTITION BY session
        ) AS nombre_etablissements
    FROM ec_panel_uai
),
top20 AS (
    SELECT
        session,
        SUM(voe_tot) AS volume_top20,
        COUNT(*) AS nombre_top20
    FROM classement
    WHERE rang <= FLOOR(nombre_etablissements * 0.20)
    GROUP BY session
),
totaux AS (
    SELECT
        session,
        SUM(voe_tot) AS volume_total
    FROM ec_panel_uai
    GROUP BY session
)
SELECT
    totaux.session,
    top20.nombre_top20,
    totaux.volume_total,
    top20.volume_top20,
    ROUND(
        top20.volume_top20 / totaux.volume_total * 100,
        2
    ) AS part_top20_pct
FROM totaux
JOIN top20
    ON totaux.session = top20.session
ORDER BY totaux.session;


