# Guide — Créer une démo Agentforce pour un client
**Résultat : réplique du site client + assistant IA Agentforce simulé, déployé sur GitHub Pages**

Durée estimée : 20–30 minutes  
Prérequis : avoir un compte GitHub

---

## Ce que tu vas obtenir

- Une page web qui ressemble au vrai site du client
- Un bouton "Assistant [Client]" en bas à droite
- Un chat qui répond aux questions sur les produits/services du client
- Une URL publique à partager (ex : `tontpseudo.github.io/nom-demo`)

---

## ÉTAPE 1 — Préparer le contexte client (2 min)

Avant d'ouvrir Claude, note ces informations :

```
Nom du client : _______________
Site web officiel : _______________
Secteur : _______________
3 sujets principaux que l'agent doit couvrir : 
  - _______________
  - _______________
  - _______________
Langue de la démo : _______________
```

---

## ÉTAPE 2 — Donner le premier prompt à Claude

Copie-colle ce prompt en remplaçant les [crochets] :

---

**PROMPT 1 — Scraping + construction de l'agent**

```
Je suis Solutions Engineer chez Salesforce. 
Je veux créer une démo Agentforce pour le client [NOM DU CLIENT].

Voici leur site web : [URL DU SITE]

Objectif : 
1. Aspire le contenu du site (FAQ, politiques, produits, services)
2. Crée un agent help/support Agentforce basé sur ce contenu
3. L'agent doit couvrir : [SUJET 1], [SUJET 2], [SUJET 3]
4. Langue : [LANGUE]

Commence par scraper le site et résume ce que tu trouves.
```

---

Attends que Claude finisse de scraper et résume le contenu trouvé.  
Si certaines pages sont bloquées, Claude va le dire et utiliser ce qu'il a trouvé.

---

## ÉTAPE 3 — Demander la démo standalone

Une fois le contenu récupéré, donne ce deuxième prompt :

---

**PROMPT 2 — Créer la démo web**

```
Parfait. Maintenant crée :

1. Une réplique fidèle du site [NOM DU CLIENT] en HTML/CSS/JS 
   - Respecte les couleurs, le logo, la structure du vrai site
   - Utilise des vraies photos (Unsplash) pour les visuels
   - Reproduis les sections principales : header, hero, contenu, footer

2. Un widget chat Agentforce intégré dans la page
   - Bouton flottant en bas à droite style Agentforce Salesforce
   - Réponses simulées basées uniquement sur le contenu scrapé du site
   - Quick replies pour les questions fréquentes
   - Typing indicator animé
   - Header du chat avec statut "En ligne"

3. Tout dans UN SEUL fichier index.html (pas de dépendances externes sauf photos)

La démo doit fonctionner en ouvrant simplement le fichier dans un navigateur.
```

---

## ÉTAPE 4 — Ajustements visuels (optionnel)

Si la page ne ressemble pas assez au vrai site :

---

**PROMPT 3 — Affiner le design**

```
La page ne ressemble pas assez au vrai site [NOM DU CLIENT].
Voici les différences :
- [décris ce qui ne va pas : couleurs, layout, sections manquantes...]

Corrige en te basant sur [URL DU SITE] pour être plus fidèle.
```

---

## ÉTAPE 5 — Publier sur GitHub

Une fois satisfait du résultat, donne ce prompt :

---

**PROMPT 4 — Déployer sur GitHub**

```
Pousse ce projet sur GitHub pour que je puisse partager un lien.
Mon repo GitHub : [URL DE TON REPO GITHUB]
Exemple : https://github.com/monpseudo/demo-[client]

Active GitHub Pages pour avoir une URL publique.
```

---

**Si tu n'as pas encore de repo GitHub :**  
Va sur github.com → New repository → nom : `demo-[nomclient]` → Create  
Puis donne l'URL à Claude.

**Si Claude dit que le réseau bloque GitHub :**  
Donne-lui ce prompt :

```
Le réseau bloque npm. Utilise git directement avec http.sslVerify false 
pour pousser vers [URL REPO]. Travaille depuis $TMPDIR.
```

---

## ÉTAPE 6 — Récupérer le lien

Une fois déployé, ton lien sera :  
`https://[ton-pseudo-github].github.io/[nom-du-repo]/`

⏱ Attends 1–2 minutes après le déploiement avant d'ouvrir le lien.

---

## Résumé des 4 prompts

| # | Prompt | Ce que ça fait |
|---|--------|----------------|
| 1 | Scraping + agent | Claude aspire le site et crée le contenu de l'agent |
| 2 | Démo web | Claude crée le fichier HTML complet avec le chat |
| 3 | Ajustements | Claude affine le design si nécessaire |
| 4 | Déploiement | Claude pousse sur GitHub et active Pages |

---

## Exemples de clients où ça fonctionne bien

Ce workflow est idéal pour des clients avec :
- Un site avec du contenu FAQ accessible (pas derrière login)
- Des politiques / CGV publiques
- Un programme de fidélité ou catalogue produits en ligne

**Secteurs qui marchent particulièrement bien :**
- Hôtellerie (Accor, Marriott, Hilton...)
- E-commerce / retail (pages produits, politique retour)
- Banque / assurance (FAQ produits, tarifs publics)
- Santé (FAQ patients, prise de rendez-vous)
- Telecom (forfaits, assistance)

---

## En cas de problème

| Problème | Solution |
|----------|----------|
| Site bloqué au scraping | Demander à Claude d'essayer d'autres URLs du même site |
| Images qui n'apparaissent pas | Demander à Claude de remplacer les images Unsplash par des dégradés CSS |
| Page trop différente du vrai site | Prompt 3 avec description précise des écarts |
| GitHub bloqué par le réseau | Utiliser le prompt avec `http.sslVerify false` |
| Lien GitHub Pages = 404 | Attendre 2 min, le build prend du temps |

---

*Guide créé par Marie Lemée — Salesforce SE France*  
*Basé sur la démo Accor ALL Agentforce*
