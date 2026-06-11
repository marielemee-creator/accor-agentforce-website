/**
 * Contrôleur Apex pour le widget chat Agentforce Accor.
 * Gère les sessions et messages via l'API Agentforce Session REST.
 */
public with sharing class AccorAgentController {

    // ─── Créer une session Agentforce ────────────────────────────────────
    @AuraEnabled
    public static String createSession(String agentApiName) {
        try {
            String endpoint = URL.getSalesforceBaseUrl().toExternalForm()
                + '/services/data/v62.0/einstein/ai-agent/sessions';

            Map<String, Object> body = new Map<String, Object>{
                'externalSessionKey' => 'accor-' + UserInfo.getUserId() + '-' + System.currentTimeMillis(),
                'instanceConfig'     => new Map<String, Object>{
                    'endpoint' => URL.getSalesforceBaseUrl().toExternalForm()
                },
                'streamingCapabilities' => new Map<String, Object>{
                    'chunkTypes' => new List<String>{ 'Text' }
                },
                'bypassUser' => true
            };

            HttpRequest req = buildRequest('POST', endpoint, JSON.serialize(body));
            HttpResponse res = new Http().send(req);

            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(res.getBody());
                return (String) parsed.get('sessionId');
            }
            throw new AuraHandledException('Erreur création session (' + res.getStatusCode() + '): ' + res.getBody());
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Impossible de démarrer l\'agent: ' + e.getMessage());
        }
    }

    // ─── Envoyer un message et récupérer la réponse ──────────────────────
    @AuraEnabled
    public static String sendMessage(String sessionId, String userMessage, Integer sequenceId) {
        try {
            String endpoint = URL.getSalesforceBaseUrl().toExternalForm()
                + '/services/data/v62.0/einstein/ai-agent/sessions/'
                + sessionId + '/messages';

            Map<String, Object> body = new Map<String, Object>{
                'message' => new Map<String, Object>{
                    'sequenceId'    => sequenceId,
                    'type'          => 'StaticContentMessage',
                    'staticContent' => new Map<String, Object>{
                        'formatType' => 'Text',
                        'text'       => userMessage
                    }
                }
            };

            HttpRequest req = buildRequest('POST', endpoint, JSON.serialize(body));
            HttpResponse res = new Http().send(req);

            if (res.getStatusCode() == 200 || res.getStatusCode() == 201) {
                return parseAgentReply(res.getBody());
            }
            if (res.getStatusCode() == 404) {
                throw new AuraHandledException('SESSION_EXPIRED');
            }
            throw new AuraHandledException('Erreur envoi message (' + res.getStatusCode() + '): ' + res.getBody());
        } catch (AuraHandledException e) {
            throw e;
        } catch (Exception e) {
            throw new AuraHandledException('Erreur communication agent: ' + e.getMessage());
        }
    }

    // ─── Terminer une session ────────────────────────────────────────────
    @AuraEnabled
    public static void endSession(String sessionId) {
        try {
            String endpoint = URL.getSalesforceBaseUrl().toExternalForm()
                + '/services/data/v62.0/einstein/ai-agent/sessions/' + sessionId;
            HttpRequest req = buildRequest('DELETE', endpoint, null);
            new Http().send(req);
        } catch (Exception e) {
            // Session déjà expirée — ignorer
        }
    }

    // ─── Helpers privés ──────────────────────────────────────────────────

    private static HttpRequest buildRequest(String method, String endpoint, String body) {
        HttpRequest req = new HttpRequest();
        req.setEndpoint(endpoint);
        req.setMethod(method);
        req.setHeader('Authorization', 'Bearer ' + UserInfo.getSessionId());
        req.setHeader('Content-Type', 'application/json');
        req.setHeader('Accept', 'application/json');
        req.setTimeout(30000);
        if (body != null) req.setBody(body);
        return req;
    }

    /**
     * Analyse la réponse SSE (Server-Sent Events) de l'API Agentforce.
     * Format attendu : lignes "data: {json}" séparées par \n\n
     * On concatène les ChunkEvent.message.text et ignorons EndOfTurn.
     */
    private static String parseAgentReply(String rawBody) {
        if (String.isBlank(rawBody)) return '';

        String fullText = '';

        // L'API peut retourner JSON direct ou SSE
        if (rawBody.trim().startsWith('{')) {
            // JSON direct (non-streaming)
            try {
                Map<String, Object> parsed = (Map<String, Object>) JSON.deserializeUntyped(rawBody);
                Object msg = parsed.get('message');
                if (msg instanceof Map<String, Object>) {
                    Object text = ((Map<String, Object>) msg).get('text');
                    return text != null ? String.valueOf(text) : '';
                }
            } catch (Exception e) { /* fall through */ }
        }

        // SSE : découper par lignes "data: {...}"
        for (String line : rawBody.split('\n')) {
            line = line.trim();
            if (!line.startsWith('data:')) continue;

            String jsonPart = line.substringAfter('data:').trim();
            if (String.isBlank(jsonPart) || jsonPart == '[DONE]') continue;

            try {
                Map<String, Object> evt = (Map<String, Object>) JSON.deserializeUntyped(jsonPart);
                String evtType = (String) evt.get('type');

                if (evtType == 'ChunkEvent' || evtType == 'TextChunk') {
                    Object msgObj = evt.get('message');
                    if (msgObj instanceof Map<String, Object>) {
                        Object textObj = ((Map<String, Object>) msgObj).get('text');
                        if (textObj != null) fullText += String.valueOf(textObj);
                    }
                }
                // EndOfTurn, BotSessionEndedEvent etc. → ignorer
            } catch (Exception e) { /* ligne malformée, ignorer */ }
        }

        return fullText.trim();
    }
}
