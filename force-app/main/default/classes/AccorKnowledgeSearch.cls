/**
 * Invocable Apex pour l'agent Accor Help.
 * Cherche dans les Knowledge Articles Salesforce ou retourne le contenu embarqué
 * si aucun article publié n'est trouvé (mode démo autonome).
 */
public class AccorKnowledgeSearch {

    public class Request {
        @InvocableVariable(
            label='Question client'
            description='La question posée par le client'
            required=true
        )
        public String query;

        @InvocableVariable(
            label='Catégorie'
            description='Catégorie de la recherche : reservations, programme_all, hotels_marques'
            required=false
        )
        public String topic;
    }

    public class Result {
        @InvocableVariable(
            label='Réponse'
            description='Réponse extraite de la base de connaissances Accor'
        )
        public String answer;

        @InvocableVariable(
            label='Source URL'
            description='URL vers la page Accor correspondante'
        )
        public String sourceUrl;
    }

    @InvocableMethod(
        label='Recherche Accor Knowledge'
        description='Recherche dans la base de connaissances Accor pour répondre aux questions clients'
    )
    public static List<Result> search(List<Request> requests) {
        List<Result> results = new List<Result>();

        for (Request req : requests) {
            Result r = new Result();
            String q = req.query != null ? req.query.toLowerCase() : '';
            String cat = req.topic != null ? req.topic.toLowerCase() : '';

            // Priorité 1 : chercher dans les Knowledge Articles publiés
            List<Knowledge__kav> articles = new List<Knowledge__kav>();
            try {
                articles = [
                    SELECT Title, Answer__c, UrlName
                    FROM Knowledge__kav
                    WHERE PublishStatus = 'Online'
                      AND Language = 'fr'
                      AND (Title LIKE :('%' + req.query + '%')
                           OR Answer__c LIKE :('%' + req.query + '%'))
                    WITH USER_MODE
                    LIMIT 3
                ];
            } catch (Exception e) {
                // Knowledge non activé ou champs différents — fallback sur contenu embarqué
            }

            if (!articles.isEmpty()) {
                String answer = '';
                for (Knowledge__kav art : articles) {
                    if (art.Answer__c != null) {
                        answer += art.Answer__c + '\n\n';
                    }
                }
                r.answer = answer.trim();
                r.sourceUrl = 'https://all.accor.com/a/fr.html';
            } else {
                // Priorité 2 : contenu embarqué issu du scraping accor.com
                r.answer = getFallbackContent(q, cat);
                r.sourceUrl = getFallbackUrl(cat);
            }

            results.add(r);
        }

        return results;
    }

    private static String getFallbackContent(String query, String topic) {
        // Contenu réservations & annulations
        if (topic == 'reservations' || query.contains('annul') || query.contains('réserv')
            || query.contains('annulation') || query.contains('remboursement')
            || query.contains('modification') || query.contains('check-in') || query.contains('checkout')) {
            return getReservationsContent();
        }

        // Contenu programme ALL
        if (topic == 'programme_all' || query.contains('all') || query.contains('fidélité')
            || query.contains('points') || query.contains('statut') || query.contains('silver')
            || query.contains('gold') || query.contains('platinum') || query.contains('diamond')
            || query.contains('avantage') || query.contains('classic')) {
            return getProgrammeAllContent();
        }

        // Contenu hôtels & marques
        if (topic == 'hotels_marques' || query.contains('marque') || query.contains('hôtel')
            || query.contains('ibis') || query.contains('novotel') || query.contains('mercure')
            || query.contains('sofitel') || query.contains('pullman') || query.contains('raffles')
            || query.contains('fairmont') || query.contains('luxe') || query.contains('économique')) {
            return getHotelsMarquesContent();
        }

        // Réponse générique si aucune catégorie détectée
        return 'Je peux vous aider sur les réservations et annulations, le programme de fidélité ALL, '
            + 'ou nos marques et hôtels. Pouvez-vous préciser votre demande ?';
    }

    private static String getReservationsContent() {
        return 'POLITIQUES DE RÉSERVATION ET D\'ANNULATION ACCOR\n\n'
            + '📋 TARIFS FLEXIBLES (annulables)\n'
            + '• Annulation possible via "Consultez ou annulez votre réservation" sur all.accor.com\n'
            + '• Non-présentation : première nuit débitée, nuits suivantes annulées sans frais\n'
            + '• Interruption en cours de séjour : totalité du prix due, aucun remboursement\n\n'
            + '🔴 TARIFS NON ANNULABLES / NON REMBOURSABLES\n'
            + '• Aucune modification ni annulation possible\n'
            + '• Non-présentation : totalité des sommes conservées à titre d\'arrhes\n\n'
            + '⏰ DÉLAIS IMPORTANTS\n'
            + '• Meilleur Prix Garanti : dans les 24h post-réservation et ≥48h avant arrivée\n'
            + '• Réclamation écrite : sous 8 jours après le séjour\n'
            + '• Médiation : délai de réponse 60 jours, saisine médiateur sous 12 mois\n\n'
            + '🏊 THALASSA SEA & SPA — Règles spécifiques\n'
            + '• +21 jours avant arrivée : arrhes restituées intégralement\n'
            + '• ≤21 jours avant arrivée : totalité des arrhes conservée\n'
            + '• Modification +3 jours avant : sans frais\n'
            + '• Modification -3 jours avant : totalité du prix TTC facturée\n'
            + '• Remboursement : délai maximum 30 jours après notification d\'annulation\n\n'
            + '💳 PAIEMENT\n'
            + '• Prix affiché en devise de l\'établissement\n'
            + '• Taxe de séjour réglée sur place (sauf prépaiement en ligne)\n'
            + '• Prix garantis uniquement au moment de la réservation';
    }

    private static String getProgrammeAllContent() {
        return 'PROGRAMME DE FIDÉLITÉ ALL — ACCOR LIVE LIMITLESS\n\n'
            + '🎯 NIVEAUX DE STATUT\n\n'
            + '⚪ CLASSIC (dès l\'adhésion gratuite)\n'
            + '→ Tarif membre, Wi-Fi Premium, gain de points Reward, avantages partenaires\n\n'
            + '🥈 SILVER (10 nuits ou 2 000 pts Statut, ~800 € dépensés)\n'
            + '→ + Boisson de bienvenue, accueil prioritaire, départ tardif\n'
            + '→ Bonus +24% sur points Reward\n\n'
            + '🥇 GOLD (30 nuits ou 7 000 pts Statut, ~2 800 €)\n'
            + '→ + Garantie chambre disponible (3 jours avant), surclassement de chambre\n'
            + '→ Arrivée matinale OU départ tardif, attention personnalisée\n'
            + '→ Bonus +48% sur points Reward\n\n'
            + '💎 PLATINUM (60 nuits ou 14 000 pts Statut, ~5 600 €)\n'
            + '→ + Suite Night Upgrade, accès au lounge\n'
            + '→ Arrivée matinale ET départ tardif, service client premium\n'
            + '→ Petit déjeuner offert le week-end, 1 journée coworking Wojo offerte\n'
            + '→ Bonus +76% sur points Reward\n\n'
            + '💠 DIAMOND (26 000 pts Statut, ~10 400 €)\n'
            + '→ + Petit déjeuner quotidien (Asie-Pacifique) et week-end (mondial)\n'
            + '→ "Dining & Spa Rewards" (100 € en bons), statut Gold offert à un proche\n'
            + '→ Accès lounge Fairmont Gold\n'
            + '→ Bonus +100% sur points Reward\n\n'
            + '💳 ABONNEMENTS ALL ACCOR+\n'
            + '• ALL Accor+ Voyager : -15% toute l\'année sur +30 marques\n'
            + '• ALL Accor+ ibis : -15% sur les marques ibis uniquement\n\n'
            + '⭐ STATUT LIMITLESS : sur invitation uniquement';
    }

    private static String getHotelsMarquesContent() {
        return 'MARQUES ET HÔTELS ACCOR — +5 100 établissements dans +100 pays\n\n'
            + '🏆 LUXURY\n'
            + '• Raffles — Palace iconique, expérience légendaire\n'
            + '• Orient Express — Voyage de luxe intemporel\n'
            + '• Sofitel & Sofitel Legend — Art de vivre à la française / hôtels historiques\n'
            + '• Fairmont — Grands hôtels emblématiques\n'
            + '• Banyan Tree — Retraites luxe nature & wellness\n'
            + '• MGallery — Hôtels-boutique avec âme et histoire\n'
            + '• Rixos — Resorts all-inclusive premium\n'
            + '• Onefinestay — Locations résidences privées luxueuses\n\n'
            + '🎨 LIFESTYLE (par Ennismore)\n'
            + '• 25hours, Mama Shelter, The Hoxton, Mondrian, SLS, SO/, Delano, Hyde…\n\n'
            + '✨ PREMIUM\n'
            + '• Pullman — Hôtels affaires et loisirs premium\n'
            + '• Swissôtel — Élégance suisse\n'
            + '• Mövenpick — Qualité et gastronomie\n'
            + '• Mantis, Grand Mercure, Angsana, Peppers, Thalassa Sea & Spa…\n\n'
            + '🏨 MIDSCALE\n'
            + '• Novotel — Standard élevé pour voyages affaires et familles\n'
            + '• Mercure — Ancrage local, hôtels à personnalité\n'
            + '• Tribe — Design contemporain, voyage intelligent\n'
            + '• Adagio, Mantra, Handwritten Collection…\n\n'
            + '💰 ÉCONOMIQUE\n'
            + '• ibis — Référence économique mondiale\n'
            + '• ibis budget — Essentiel au meilleur prix\n'
            + '• ibis Styles — Budget avec design\n'
            + '• JO&JOE, Greet, Adagio access, HotelF1…';
    }

    private static String getFallbackUrl(String topic) {
        if (topic == 'reservations') {
            return 'https://all.accor.com/information/legal/internet-sales-conditions.fr.shtml';
        }
        if (topic == 'programme_all') {
            return 'https://all.accor.com/loyalty-program/cards-status-benefits/index.fr.shtml';
        }
        if (topic == 'hotels_marques') {
            return 'https://all.accor.com/brands/index.fr.shtml';
        }
        return 'https://all.accor.com/a/fr.html';
    }
}
