# Accor Help Agent — Agentforce Demo

Agent Agentforce client-facing pour Accor Hotels, groundé sur le contenu scrapé d'accor.com (juin 2026).

## Ce qui a été construit

### Contenu scrapé & embarqué

| Source | Contenu |
|--------|---------|
| `all.accor.com/loyalty-program/cards-status-benefits/` | Niveaux ALL : Classic → Diamond, points requis, avantages exacts |
| `all.accor.com/information/legal/internet-sales-conditions.fr.shtml` | CGV : politique annulation, tarifs flexibles/non-remboursables, délais |
| `all.accor.com/brands/index.fr.shtml` | 52 marques Accor par gamme (Luxury, Lifestyle, Premium, Midscale, Economy) |

### Architecture de l'agent

```
agent_router (hub)
├── reservations_annulations  ← annulations, check-in, tarifs, réclamations
├── programme_all             ← statuts Classic/Silver/Gold/Platinum/Diamond, points
├── hotels_marques            ← 52 marques, gammes, destinations
├── escalation                ← @utils.escalate → conseiller humain
└── off_topic                 ← redirection hors périmètre
```

**Backing logic** : `AccorKnowledgeSearch.cls`
- Cherche d'abord dans les Salesforce Knowledge Articles publiés (si activés)
- Fallback sur contenu Accor embarqué (démo autonome sans Knowledge)

## Déploiement rapide

```bash
# 1. Connecter l'org cible
sf org login web --alias accor-sdo

# 2. Lancer le script de déploiement
chmod +x scripts/deploy.sh
./scripts/deploy.sh accor-sdo
```

## Déploiement manuel étape par étape

### Prérequis

- Salesforce CLI (`sf`) installé
- Org avec Agentforce activé (SDO recommandé)
- Einstein Agent User existant dans l'org

### Étape 1 — Trouver l'Einstein Agent User

```bash
sf data query --json --target-org accor-sdo \
  -q "SELECT Username FROM User WHERE Profile.UserLicense.Name = 'Einstein Agent' AND IsActive = true LIMIT 5"
```

Mettre à jour `default_agent_user` dans [Accor_Help_Agent.agent](force-app/main/default/aiAuthoringBundles/Accor_Help_Agent/Accor_Help_Agent.agent) avec l'username trouvé.

### Étape 2 — Déployer l'Apex

```bash
sf project deploy start --json --target-org accor-sdo \
  --metadata "ApexClass:AccorKnowledgeSearch"
```

### Étape 3 — Valider l'agent

```bash
sf agent validate authoring-bundle --json --target-org accor-sdo \
  --api-name "Accor_Help_Agent"
```

### Étape 4 — Déployer le bundle

```bash
sf project deploy start --json --target-org accor-sdo \
  --metadata "AiAuthoringBundle:Accor_Help_Agent"
```

### Étape 5 — Preview avec live actions

```bash
# Démarrer une session de preview
sf agent preview start --json --target-org accor-sdo \
  --use-live-actions \
  --authoring-bundle "Accor_Help_Agent"

# Envoyer des messages de test (utiliser le session-id retourné)
sf agent preview send --json --target-org accor-sdo \
  --authoring-bundle "Accor_Help_Agent" \
  --session-id <SESSION_ID> \
  -u "Je veux annuler ma réservation, est-ce possible ?"

sf agent preview send --json --target-org accor-sdo \
  --authoring-bundle "Accor_Help_Agent" \
  --session-id <SESSION_ID> \
  -u "Quels sont les avantages du statut Gold ?"

sf agent preview send --json --target-org accor-sdo \
  --authoring-bundle "Accor_Help_Agent" \
  --session-id <SESSION_ID> \
  -u "Quelle est la différence entre ibis et Novotel ?"
```

### Étape 6 — Publier & Activer

```bash
sf agent publish authoring-bundle --json --target-org accor-sdo \
  --api-name "Accor_Help_Agent"

sf agent activate --json --target-org accor-sdo \
  --api-name "Accor_Help_Agent"
```

## Upgrade : Salesforce Knowledge Articles

Pour remplacer le contenu embarqué par de vrais articles Knowledge :

1. **Activer Salesforce Knowledge** dans l'org (Setup > Knowledge Settings)
2. **Créer 3 articles** (type : FAQ ou Solution) avec les champs `Title` et `Answer__c`
3. **Publier** les articles en français
4. L'Apex `AccorKnowledgeSearch` recherche automatiquement dans Knowledge en priorité

Articles suggérés :
| Titre | Contenu |
|-------|---------|
| Politique d'annulation Accor | CGV complètes scrappées |
| Programme fidélité ALL — Statuts et avantages | Niveaux Classic à Diamond |
| Marques et hôtels Accor | 52 marques par gamme |

> Si les champs Knowledge de votre org sont différents de `Answer__c`, adapter la SOQL dans `AccorKnowledgeSearch.cls` ligne ~45.

## Structure du projet

```
accor-help-agent/
├── sfdx-project.json
├── AccorHelpAgent-AgentSpec.md          ← Spec de l'agent
├── README.md
├── scripts/
│   └── deploy.sh                        ← Script déploiement guidé
└── force-app/main/default/
    ├── aiAuthoringBundles/
    │   └── Accor_Help_Agent/
    │       ├── Accor_Help_Agent.agent   ← Code Agent Script
    │       └── *.aiAuthoringBundle-meta.xml
    └── classes/
        ├── AccorKnowledgeSearch.cls     ← Backing logic Apex
        └── AccorKnowledgeSearch.cls-meta.xml
```
