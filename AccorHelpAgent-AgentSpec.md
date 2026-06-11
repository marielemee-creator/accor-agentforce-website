# Agent Spec : Accor_Help_Agent

## Purpose & Scope

Assistant virtuel client-facing pour le groupe Accor Hotels. Répond aux questions des voyageurs sur les réservations/annulations, le programme de fidélité ALL (Accor Live Limitless), et les marques/hôtels du groupe. Contenu groundé sur le site accor.com (scrapé juin 2026) embarqué dans l'Apex et prêt pour une migration vers des Salesforce Knowledge Articles.

## Behavioral Intent

- Répond toujours en français, de façon professionnelle et concise
- Base ses réponses sur les données retournées par les actions (pas de training data)
- Redirige les hors-sujets poliment vers le périmètre Accor
- Escalade vers un conseiller humain si demandé ou si situation complexe
- Pattern anti-loop : toutes les actions utilisent LLM slot-fill (`...`) pour éviter les boucles
- Backing logic : Apex invocable `AccorKnowledgeSearch` (cherche dans Knowledge, fallback contenu embarqué)

## Subagent Map

```mermaid
%%{init: {'theme':'neutral'}}%%
graph TD
    R[start_agent<br/>agent_router]

    R -->|réservations, annulations, check-in, tarifs| A[reservations_annulations]
    R -->|programme ALL, points, statuts, avantages| B[programme_all]
    R -->|marques, hôtels, gammes, destinations| C[hotels_marques]
    R -->|demande conseiller humain| E[escalation]
    R -->|hors périmètre Accor| O[off_topic]

    A -->|search_reservations apex| A
    A -->|retour menu| R
    A -->|situation complexe| E

    B -->|search_programme_all apex| B
    B -->|retour menu| R
    B -->|aide compte ALL| E

    C -->|search_hotels apex| C
    C -->|retour menu| R
    C -->|demande réservation| E

    E -->|@utils.escalate| H[Conseiller humain]
```

## Variables

- `last_topic` (mutable string = "") — Dernier sujet traité. Non utilisé pour le gating actuellement, disponible pour analytics.

## Actions & Backing Logic

### search_reservations (subagent reservations_annulations)

- **Target:** `apex://AccorKnowledgeSearch`
- **Backing Status:** EXISTS (AccorKnowledgeSearch.cls créé avec contenu Accor embarqué + recherche Knowledge)

#### Inputs

| Name | Type | Required | Source |
|------|------|----------|--------|
| query | string | Yes | LLM slot-fill (`...`) — question du client |
| topic | string | No | Littéral `"reservations"` injecté par l'instruction |

#### Outputs

| Name | Type | Visible to User? | Notes |
|------|------|-----------------|-------|
| answer | string | **Oui** (`filter_from_agent: False`) | Corps de la réponse knowledge |
| sourceUrl | string | **Oui** (`filter_from_agent: False`) | URL de référence |

---

### search_programme_all (subagent programme_all)

- **Target:** `apex://AccorKnowledgeSearch` (même classe, topic différent)
- **Backing Status:** EXISTS

#### Inputs / Outputs : identiques à search_reservations (topic = `"programme_all"`)

---

### search_hotels (subagent hotels_marques)

- **Target:** `apex://AccorKnowledgeSearch` (même classe, topic différent)
- **Backing Status:** EXISTS

#### Inputs / Outputs : identiques à search_reservations (topic = `"hotels_marques"`)

---

## Gating Logic

Aucune condition `available when` dans cette version — chaque subagent expose son action de recherche librement. Anti-loop assuré par :
1. LLM slot-fill (`with query = ...`) : l'action ne se déclenche que quand le LLM a une question à soumettre
2. Instructions explicites post-action : "Ne dites pas... répondez directement" + `Do NOT use the show_command tool`

## Architecture Pattern

**Hub-and-Spoke** : `agent_router` (hub) route vers 3 subagents domaine + 1 escalation + 1 off-topic. Chaque subagent peut revenir au hub via transition `go_back`. Pas de délégation avec retour — les transitions sont des handoffs permanents.

## Agent Configuration

- **developer_name:** `Accor_Help_Agent`
- **agent_label:** `Accor Assistant`
- **agent_type:** `AgentforceServiceAgent` — agent client-facing déployé sur canal messaging (web, appli)
- **default_agent_user:** À renseigner après query Einstein Agent User — voir README.md
- **Langue par défaut:** `fr_FR`
- **Locale additionnelle:** `en_US` (questions en anglais supportées)
