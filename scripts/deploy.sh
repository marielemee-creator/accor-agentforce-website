#!/bin/bash
# Script de déploiement de l'Accor Help Agent
# Usage: ./scripts/deploy.sh <org-alias>

set -e
ORG="${1:-}"

if [ -z "$ORG" ]; then
  echo "Usage: ./scripts/deploy.sh <org-alias>"
  echo "Exemple: ./scripts/deploy.sh accor-sdo"
  exit 1
fi

echo "=== Accor Help Agent — Déploiement sur $ORG ==="

# 1. Trouver l'Einstein Agent User
echo ""
echo "--- Étape 1 : Vérification Einstein Agent User ---"
sf data query --json --target-org "$ORG" \
  -q "SELECT Username FROM User WHERE Profile.UserLicense.Name = 'Einstein Agent' AND IsActive = true LIMIT 5"

echo ""
echo "⚠️  IMPORTANT : Mettre à jour default_agent_user dans Accor_Help_Agent.agent"
echo "   Remplacer 'agent@accor-demo.org' par l'username ci-dessus."
echo "   Appuyer sur Entrée une fois la mise à jour effectuée..."
read -r

# 2. Déployer la classe Apex
echo ""
echo "--- Étape 2 : Déploiement Apex AccorKnowledgeSearch ---"
sf project deploy start --json --target-org "$ORG" \
  --metadata "ApexClass:AccorKnowledgeSearch"

# 3. Valider la compilation de l'agent
echo ""
echo "--- Étape 3 : Validation Agent Script ---"
sf agent validate authoring-bundle --json --target-org "$ORG" \
  --api-name "Accor_Help_Agent"

# 4. Déployer l'authoring bundle
echo ""
echo "--- Étape 4 : Déploiement AiAuthoringBundle ---"
sf project deploy start --json --target-org "$ORG" \
  --metadata "AiAuthoringBundle:Accor_Help_Agent"

# 5. Preview avec live actions
echo ""
echo "--- Étape 5 : Preview live ---"
echo "Lancement du preview. Envoyez des messages de test :"
echo "  - 'Je veux annuler ma réservation'"
echo "  - 'Quels sont les avantages Gold ?'"
echo "  - 'Quelle est la différence entre ibis et Novotel ?'"
echo ""
sf agent preview start --json --target-org "$ORG" \
  --use-live-actions \
  --authoring-bundle "Accor_Help_Agent"

echo ""
echo "✅ Déploiement terminé. Après validation du preview :"
echo "   sf agent publish authoring-bundle --json --target-org $ORG --api-name Accor_Help_Agent"
echo "   sf agent activate --json --target-org $ORG --api-name Accor_Help_Agent"
