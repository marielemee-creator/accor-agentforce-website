import { LightningElement, track } from 'lwc';

const DESTINATIONS = [
    { id: 'd1', name: 'Paris', tag: 'Coup de cœur', price: '89 €', bgStyle: 'background: linear-gradient(160deg,#1a237e,#283593);' },
    { id: 'd2', name: 'Barcelone', tag: 'Tendance', price: '74 €', bgStyle: 'background: linear-gradient(160deg,#b71c1c,#c62828);' },
    { id: 'd3', name: 'Dubaï', tag: 'Luxe', price: '159 €', bgStyle: 'background: linear-gradient(160deg,#e65100,#ef6c00);' },
    { id: 'd4', name: 'Bali', tag: 'Escapade', price: '112 €', bgStyle: 'background: linear-gradient(160deg,#1b5e20,#2e7d32);' },
    { id: 'd5', name: 'Tokyo', tag: 'Nouveauté', price: '145 €', bgStyle: 'background: linear-gradient(160deg,#4a148c,#6a1b9a);' },
];

const BRANDS = {
    luxury: [
        { id: 'b1', name: 'Raffles', initials: 'R', desc: 'Palace iconique, expérience légendaire' },
        { id: 'b2', name: 'Fairmont', initials: 'F', desc: 'Grands hôtels emblématiques' },
        { id: 'b3', name: 'Sofitel', initials: 'SO', desc: 'Art de vivre à la française' },
        { id: 'b4', name: 'MGallery', initials: 'MG', desc: 'Hôtels-boutique avec âme' },
        { id: 'b5', name: 'Banyan Tree', initials: 'BT', desc: 'Retraites luxe & wellness' },
        { id: 'b6', name: 'Orient Express', initials: 'OE', desc: 'Voyage de luxe intemporel' },
    ],
    lifestyle: [
        { id: 'b7', name: 'Mama Shelter', initials: 'MS', desc: 'Esprit urbain, design décalé' },
        { id: 'b8', name: 'The Hoxton', initials: 'HX', desc: 'Ouvert sur la ville' },
        { id: 'b9', name: 'Mondrian', initials: 'MO', desc: 'Lifestyle et art de vivre' },
        { id: 'b10', name: '25hours', initials: '25', desc: 'Chaque hôtel raconte une histoire' },
        { id: 'b11', name: 'SLS', initials: 'SLS', desc: 'Audace et sensualité' },
        { id: 'b12', name: 'SO/', initials: 'SO/', desc: 'Provocateur et élégant' },
    ],
    premium: [
        { id: 'b13', name: 'Pullman', initials: 'PU', desc: 'Voyage premium, bien-être' },
        { id: 'b14', name: 'Mövenpick', initials: 'MV', desc: 'Qualité suisse, gastronomie' },
        { id: 'b15', name: 'Swissôtel', initials: 'SW', desc: 'Élégance et précision suisse' },
        { id: 'b16', name: 'Grand Mercure', initials: 'GM', desc: 'Ancrage local, grand confort' },
        { id: 'b17', name: 'Mantis', initials: 'MA', desc: 'Conservation & luxe durable' },
        { id: 'b18', name: 'Thalassa', initials: 'TH', desc: 'Bien-être marin & spa' },
    ],
    midscale: [
        { id: 'b19', name: 'Novotel', initials: 'NO', desc: 'Équilibre, espace, famille' },
        { id: 'b20', name: 'Mercure', initials: 'ME', desc: 'Personnalité locale unique' },
        { id: 'b21', name: 'Tribe', initials: 'TR', desc: 'Design intelligent, prix juste' },
        { id: 'b22', name: 'Adagio', initials: 'AD', desc: 'Appart\'hôtel, liberté totale' },
        { id: 'b23', name: 'Mantra', initials: 'MN', desc: 'Appartements en Australie-Pacifique' },
        { id: 'b24', name: 'Handwritten', initials: 'HW', desc: 'Collection hôtels signature' },
    ],
    economy: [
        { id: 'b25', name: 'ibis', initials: 'ibis', desc: 'La référence mondiale du budget' },
        { id: 'b26', name: 'ibis budget', initials: 'ib.', desc: 'L\'essentiel au meilleur prix' },
        { id: 'b27', name: 'ibis Styles', initials: 'iS', desc: 'Budget avec du style' },
        { id: 'b28', name: 'JO&JOE', initials: 'J&J', desc: 'Hostel nouvelle génération' },
        { id: 'b29', name: 'Greet', initials: 'GR', desc: 'Responsable et accessible' },
        { id: 'b30', name: 'HotelF1', initials: 'F1', desc: 'Simplicité et efficacité' },
    ],
};

const OFFERS = [
    { id: 'o1', brand: 'Novotel', title: 'Week-end Paris Bercy', location: 'Paris, France', price: '129 €', badge: '-20%', bgStyle: 'background: linear-gradient(160deg,#1565c0,#1976d2);' },
    { id: 'o2', brand: 'ibis Styles', title: 'Séjour Barcelone Centre', location: 'Barcelone, Espagne', price: '79 €', badge: 'EARLY BIRD', bgStyle: 'background: linear-gradient(160deg,#c62828,#d32f2f);' },
    { id: 'o3', brand: 'Pullman', title: 'Business &amp; Leisure Dubaï', location: 'Dubaï, EAU', price: '195 €', badge: 'MEMBRES ALL', bgStyle: 'background: linear-gradient(160deg,#4527a0,#512da8);' },
];

const ALL_STATUTS = [
    { id: 's1', label: 'Classic', style: 'background:#9e9e9e;color:#fff;' },
    { id: 's2', label: 'Silver', style: 'background:#78909c;color:#fff;' },
    { id: 's3', label: 'Gold', style: 'background:#f9a825;color:#fff;' },
    { id: 's4', label: 'Platinum', style: 'background:#37474f;color:#fff;' },
    { id: 's5', label: 'Diamond', style: 'background: linear-gradient(90deg,#1565c0,#4a148c);color:#fff;' },
];

export default class AccorHomePage extends LightningElement {
    @track showSejoursMenu = false;
    @track showFideliteMenu = false;
    @track activeBrandCat = 'luxury';
    @track destination = '';
    @track checkIn = '';
    @track checkOut = '';
    @track guestsLabel = '2 adultes · 1 chambre';
    @track usePoints = false;

    destinations = DESTINATIONS;
    allStatuts = ALL_STATUTS;
    offers = OFFERS;

    get brandCategories() {
        return [
            { id: 'luxury',    label: 'Luxury',    tabClass: this._tabClass('luxury') },
            { id: 'lifestyle', label: 'Lifestyle', tabClass: this._tabClass('lifestyle') },
            { id: 'premium',   label: 'Premium',   tabClass: this._tabClass('premium') },
            { id: 'midscale',  label: 'Midscale',  tabClass: this._tabClass('midscale') },
            { id: 'economy',   label: 'Economy',   tabClass: this._tabClass('economy') },
        ];
    }

    get activeBrands() {
        return BRANDS[this.activeBrandCat] || [];
    }

    _tabClass(cat) {
        return 'brands-tab' + (cat === this.activeBrandCat ? ' active' : '');
    }

    handleNavClick(event) {
        const menu = event.currentTarget.dataset.menu;
        this.showSejoursMenu  = (menu === 'sejours')  ? !this.showSejoursMenu  : false;
        this.showFideliteMenu = (menu === 'fidelite') ? !this.showFideliteMenu : false;
    }

    handleBrandCatClick(event) {
        this.activeBrandCat = event.currentTarget.dataset.cat;
    }

    handleDestinationInput(event) {
        this.destination = event.target.value;
    }

    handleCheckInInput(event) {
        this.checkIn = event.target.value;
    }

    handleCheckOutInput(event) {
        this.checkOut = event.target.value;
    }

    handleGuestsClick() {
        // Démo : toggle entre 2 options
        this.guestsLabel = this.guestsLabel === '2 adultes · 1 chambre'
            ? '2 adultes · 2 chambres'
            : '2 adultes · 1 chambre';
    }

    handleSearch() {
        const dest = this.destination || 'toutes destinations';
        this.dispatchEvent(new CustomEvent('search', {
            detail: { destination: dest, checkIn: this.checkIn, checkOut: this.checkOut }
        }));
    }

    handleReservationClick() {
        this.destination = '';
        this.template.querySelector('.search-destination input')?.focus();
    }

    handleDestCardClick(event) {
        this.destination = event.currentTarget.dataset.dest;
    }
}
