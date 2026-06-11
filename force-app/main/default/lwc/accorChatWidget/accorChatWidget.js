import { LightningElement, api, track } from 'lwc';
import createSession  from '@salesforce/apex/AccorAgentController.createSession';
import sendMessage    from '@salesforce/apex/AccorAgentController.sendMessage';
import endSession     from '@salesforce/apex/AccorAgentController.endSession';

const QUICK_REPLIES = [
    { id: 'qr1', label: '🏨 Annuler une réservation',   text: 'Comment annuler ma réservation ?' },
    { id: 'qr2', label: '⭐ Programme ALL',              text: 'Quels sont les avantages du programme ALL ?' },
    { id: 'qr3', label: '🏷️ Nos marques',               text: 'Quelle est la différence entre ibis et Novotel ?' },
    { id: 'qr4', label: '💎 Statut Gold',                text: 'Quels sont les avantages du statut Gold ?' },
];

const POST_REPLIES = [
    { id: 'pr1', label: 'Autre question',   text: 'J\'ai une autre question' },
    { id: 'pr2', label: 'Parler à un agent', text: 'Je souhaite parler à un conseiller' },
];

let msgCounter = 0;
function makeId() { return 'msg-' + (++msgCounter); }
function nowTime() {
    const d = new Date();
    return d.getHours().toString().padStart(2,'0') + ':' + d.getMinutes().toString().padStart(2,'0');
}

export default class AccorChatWidget extends LightningElement {
    @api agentApiName = 'Accor_Help_Agent';
    @api agentLabel   = 'Assistant Accor';

    @track panelState  = 'closed';   // closed | open | minimized
    @track messages    = [];
    @track inputText   = '';
    @track isLoading   = false;
    @track hasError    = false;
    @track showWelcome = true;
    @track showPostReplies = false;
    @track hasUnread   = false;
    @track unreadCount = 0;

    sessionId    = null;
    sequenceId   = 1;
    quickReplies = QUICK_REPLIES;
    postReplies  = POST_REPLIES;

    // ─── State getters ───────────────────────────────────────
    get isClosed()    { return this.panelState === 'closed'; }
    get isOpen()      { return this.panelState === 'open'; }
    get isMinimized() { return this.panelState === 'minimized'; }
    get isSendDisabled() { return this.isLoading || !this.inputText.trim(); }

    // ─── Open / close ─────────────────────────────────────────
    async openChat() {
        this.panelState = 'open';
        this.hasUnread  = false;
        this.unreadCount = 0;

        if (!this.sessionId) {
            await this._startSession();
        }
        this._scrollToBottom();
    }

    closeChat() {
        this._endSession();
        this.panelState = 'closed';
    }

    minimizeChat() {
        this.panelState = 'minimized';
    }

    closeFromMinimized(event) {
        event.stopPropagation();
        this._endSession();
        this.panelState = 'closed';
    }

    // ─── Session management ───────────────────────────────────
    async _startSession() {
        try {
            this.sessionId = await createSession({ agentApiName: this.agentApiName });
        } catch (e) {
            this._addErrorMessage('Impossible de démarrer la session. Veuillez réessayer.');
        }
    }

    async _endSession() {
        if (this.sessionId) {
            try { await endSession({ sessionId: this.sessionId }); } catch (e) { /* ignore */ }
            this.sessionId   = null;
            this.sequenceId  = 1;
        }
    }

    async reconnect() {
        this.hasError = false;
        this.messages = [];
        this.showWelcome = true;
        this.sessionId = null;
        this.sequenceId = 1;
        await this._startSession();
    }

    // ─── Quick replies ─────────────────────────────────────────
    handleQuickReply(event) {
        const text = event.currentTarget.dataset.text;
        this.inputText = text;
        this.showPostReplies = false;
        this._doSend();
    }

    // ─── Input handling ────────────────────────────────────────
    handleInput(event) {
        this.inputText = event.target.value;
    }

    handleKeyDown(event) {
        if (event.key === 'Enter' && !event.shiftKey) {
            event.preventDefault();
            if (!this.isSendDisabled) this._doSend();
        }
    }

    sendMessage() {
        if (!this.isSendDisabled) this._doSend();
    }

    // ─── Core send ─────────────────────────────────────────────
    async _doSend() {
        const text = this.inputText.trim();
        if (!text) return;

        this.showWelcome = false;
        this.showPostReplies = false;
        this.inputText   = '';
        this.isLoading   = true;
        this.hasError    = false;

        // Message utilisateur
        this._addMessage({ text, isAgent: false });

        // Indicateur de frappe agent
        const loadingId = this._addLoadingBubble();

        try {
            if (!this.sessionId) await this._startSession();

            const reply = await sendMessage({
                sessionId:  this.sessionId,
                userMessage: text,
                sequenceId: this.sequenceId++,
            });

            this._removeMessage(loadingId);
            this._addMessage({ text: reply || 'Je n\'ai pas pu répondre. Veuillez réessayer.', isAgent: true });
            this.showPostReplies = true;

        } catch (e) {
            this._removeMessage(loadingId);
            this._addErrorMessage('Une erreur est survenue. Veuillez réessayer.');
            this.hasError = true;
        } finally {
            this.isLoading = false;
            this._scrollToBottom();
        }
    }

    // ─── Message helpers ──────────────────────────────────────
    _addMessage({ text, isAgent, isLoading = false }) {
        const id = makeId();
        this.messages = [...this.messages, {
            id,
            text,
            isAgent,
            isLoading,
            time: nowTime(),
            wrapClass:  'msg-wrap ' + (isAgent ? 'msg-agent' : 'msg-user'),
            bubbleClass: 'msg-bubble ' + (isAgent ? 'bubble-agent' : 'bubble-user'),
        }];
        return id;
    }

    _addLoadingBubble() {
        return this._addMessage({ text: '', isAgent: true, isLoading: true });
    }

    _removeMessage(id) {
        this.messages = this.messages.filter(m => m.id !== id);
    }

    _addErrorMessage(text) {
        this._addMessage({ text, isAgent: true });
    }

    _scrollToBottom() {
        // eslint-disable-next-line @lwc/lwc/no-async-operation
        setTimeout(() => {
            const body = this.refs.chatBody;
            if (body) body.scrollTop = body.scrollHeight;
        }, 50);
    }

    clearHistory() {
        this._endSession();
        this.messages = [];
        this.showWelcome = true;
        this.showPostReplies = false;
        this.sequenceId = 1;
    }
}
