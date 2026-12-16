"""API du projet Parcoursup : consultation des candidatures et des indicateurs."""

import os
import secrets

from fastapi import Depends, FastAPI, HTTPException, Query, Security
from fastapi.security import APIKeyHeader
from base import lire
from pathlib import Path
from fastapi.responses import PlainTextResponse

cle_api = APIKeyHeader(name="X-API-Key", auto_error=False)


def verifier_cle(cle: str | None = Security(cle_api)):
    """Vérifie la clé d'accès à l'API."""
    attendue = os.getenv("API_CLE", "")

    if not cle or not attendue or not secrets.compare_digest(cle, attendue):
        raise HTTPException(
            status_code=401,
            detail="Clé d'API absente ou incorrecte."
        )


app = FastAPI(
    title="API Parcoursup - Écoles de commerce",
    description=(
        "API de consultation des candidatures et des indicateurs "
        "d'évolution et de concentration des vœux dans les écoles "
        "de commerce post-bac."
    ),
    version="1.0",
    dependencies=[Depends(verifier_cle)],
)


@app.get("/", tags=["Accueil"], summary="Vérifier le fonctionnement de l'API")
def accueil():
    return {
        "message": "Bienvenue sur l'API Parcoursup",
        "documentation": "/docs"
    }


# 1. Référentiel des établissements
@app.get(
    "/etablissements",
    tags=["Référentiel"],
    summary="Consulter la liste des établissements"
)
def etablissements():
    """Renvoie les codes UAI des établissements du panel."""
    return lire("""
        SELECT DISTINCT cod_uai
        FROM ec_panel_uai
        ORDER BY cod_uai
    """)


# 2. Consulter un établissement précis
@app.get(
    "/etablissements/{code}",
    tags=["Référentiel"],
    summary="Consulter un établissement par son code UAI"
)
def un_etablissement(code: str):
    resultat = lire("""
        SELECT DISTINCT cod_uai, nom_etablissement
        FROM ec_panel_uai
        WHERE cod_uai = :code
    """, code=code)

    if not resultat:
        raise HTTPException(
            status_code=404,
            detail=f"Établissement {code} inconnu."
        )

    return resultat[0]


# 3. Consulter les candidatures par établissement et par session
@app.get(
    "/candidatures",
    tags=["Données"],
    summary="Consulter les volumes de candidatures"
)
def candidatures(
    session: int | None = Query(None, description="Année de session"),
    cod_uai: str | None = Query(None, description="Code UAI de l'établissement")
):
    return lire("""
        SELECT cod_uai, session, volume_candidatures
        FROM kpi2_etablissements
        WHERE (:session IS NULL OR session = :session)
          AND (:cod_uai IS NULL OR cod_uai = :cod_uai)
        ORDER BY session, cod_uai
    """, session=session, cod_uai=cod_uai)


# 4. KPI 1 : évolution globale des candidatures
@app.get(
    "/kpi1",
    tags=["Indicateurs"],
    summary="Évolution globale des candidatures"
)
def kpi1():
    return lire("""
        SELECT session, volume_candidatures, evolution_pct
        FROM kpi1_global
        ORDER BY session
    """)

# 5. KPI 2 : évolution des candidatures par établissement
@app.get(
    "/kpi2",
    tags=["Indicateurs"],
    summary="Évolution des candidatures par établissement"
)
def kpi2(
    session: int | None = Query(None, description="Année de session"),
    cod_uai: str | None = Query(None, description="Code UAI de l'établissement")
):
    return lire("""
        SELECT
            actuel.cod_uai,
            actuel.nom_etablissement,
            actuel.session,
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
        WHERE (:session IS NULL OR actuel.session = :session)
          AND (:cod_uai IS NULL OR actuel.cod_uai = :cod_uai)
        ORDER BY actuel.cod_uai, actuel.session
    """, session=session, cod_uai=cod_uai)


# 6. KPI 3 : concentration des candidatures
@app.get(
    "/kpi3",
    tags=["Indicateurs"],
    summary="Concentration des candidatures sur le Top 20 %"
)
def kpi3():
    return lire("""
        SELECT session, volume_total, volume_top20, concentration_pct
        FROM kpi3_concentration
        ORDER BY session
    """)

@app.get("/documentation", response_class=PlainTextResponse)
def documentation():
    chemin = Path(__file__).parent / "README.md"
    return chemin.read_text(encoding="utf-8")