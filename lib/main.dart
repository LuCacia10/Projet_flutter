import 'package:flutter/material.dart';

void main() {
  runApp(const CitizenAdminApp());
}

class CitizenAdminApp extends StatelessWidget {
  const CitizenAdminApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Rendez-vous Admin - Service Public',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2563EB),
          primary: const Color(0xFF2563EB),
          surface: const Color(0xFFF8FAFC),
        ),
        scaffoldBackgroundColor: const Color(0xFF0F172A),
      ),
      home: const MainAppScreen(),
    );
  }
}

// ---------------------------------------------------------------------------
// MODÈLES DE DONNÉES
// ---------------------------------------------------------------------------
class UserProfile {
  final String id;
  final String fullName;
  final String email;
  final String phone;
  final String role; // 'citizen' ou 'agent'

  UserProfile({
    required this.id,
    required this.fullName,
    required this.email,
    required this.phone,
    required this.role,
  });
}

class ServiceItem {
  final String id;
  final String title;
  final String category;
  final String duration;
  final String defaultCounter;
  final IconData icon;
  final List<String> requiredDocs;

  const ServiceItem({
    required this.id,
    required this.title,
    required this.category,
    required this.duration,
    required this.defaultCounter,
    required this.icon,
    required this.requiredDocs,
  });
}

const List<ServiceItem> kServices = [
  ServiceItem(
    id: 'pass',
    title: 'Passeport biométrique',
    category: 'Titres d\'identité',
    duration: '20 min',
    defaultCounter: 'Guichet 01 - Titres',
    icon: Icons.badge_rounded,
    requiredDocs: [
      'Photo d\'identité conforme (-6 mois)',
      'Justificatif de domicile récent',
      'Timbre fiscal électronique',
    ],
  ),
  ServiceItem(
    id: 'cni',
    title: 'Carte Nationale d\'Identité (CNI)',
    category: 'Titres d\'identité',
    duration: '15 min',
    defaultCounter: 'Guichet 02 - CNI',
    icon: Icons.credit_card_rounded,
    requiredDocs: [
      'Ancienne CNI ou déclaration de perte',
      'Extrait d\'acte de naissance avec filiation',
      'Justificatif de domicile',
    ],
  ),
  ServiceItem(
    id: 'etat_civil',
    title: 'Actes d\'État Civil & Mariage',
    category: 'État Civil',
    duration: '15 min',
    defaultCounter: 'Guichet 03 - Actes',
    icon: Icons.family_restroom_rounded,
    requiredDocs: [
      'Pièce d\'identité du demandeur',
      'Livret de famille',
      'Formulaire de demande complété',
    ],
  ),
  ServiceItem(
    id: 'permis',
    title: 'Permis de conduire & Cartes grises',
    category: 'Mobilité',
    duration: '25 min',
    defaultCounter: 'Guichet 04 - Mobilité',
    icon: Icons.directions_car_rounded,
    requiredDocs: [
      'Pièce d\'identité en cours de validité',
      'Code photo-signature numérique',
      'Justificatif de domicile (-3 mois)',
    ],
  ),
];

class AppointmentRecord {
  final String id;
  final String ticketNumber;
  final String serviceTitle;
  final String agency;
  final String counter;
  final String citizenName;
  final String citizenPhone;
  final String date;
  final String time;
  String status; // 'Confirmé', 'En attente', 'En cours', 'Terminé', 'Annulé'

  AppointmentRecord({
    required this.id,
    required this.ticketNumber,
    required this.serviceTitle,
    required this.agency,
    required this.counter,
    required this.citizenName,
    required this.citizenPhone,
    required this.date,
    required this.time,
    this.status = 'Confirmé',
  });
}

// ---------------------------------------------------------------------------
// ÉCRAN PRINCIPAL AVEC HEADER + NAVIGATION
// ---------------------------------------------------------------------------
class MainAppScreen extends StatefulWidget {
  const MainAppScreen({super.key});

  @override
  State<MainAppScreen> createState() => _MainAppScreenState();
}

class _MainAppScreenState extends State<MainAppScreen> {
  String _activeView = 'citizen'; // 'citizen' ou 'agent'
  int _activeTab = 0; // 0: Services, 1: Mes RDV, 2: Profil
  bool _isMobileFrame = true;

  // Utilisateur connecté (null au début pour laisser le visiteur se connecter)
  UserProfile? _currentUser;

  // Liste des rendez-vous
  final List<AppointmentRecord> _appointments = [];

  final List<String> _notifications = [
    'Bienvenue sur le portail citoyen des rendez-vous.',
    'Les créneaux de la semaine prochaine sont disponibles.',
  ];

  String _currentCallingTicket = 'A-100';

  void _addNewAppointment(AppointmentRecord rdv) {
    setState(() {
      _appointments.insert(0, rdv);
      _notifications.insert(
        0,
        'RDV confirmé pour ${rdv.serviceTitle} (Ticket ${rdv.ticketNumber})',
      );
      _activeTab = 1; // Basculer automatiquement sur l'onglet Mes RDV
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0B1120),
      body: Column(
        children: [
          // 1. TOP HEADER (COMPLET AVEC BOUTONS D'ACCÈS)
          _buildTopHeader(),

          // 2. CORPS PRINCIPAL
          Expanded(
            child:
                _activeView == 'agent'
                    ? _buildAgentDashboard()
                    : _buildCitizenViewContainer(),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // BARRE SUPÉRIEURE (HEADER)
  // -------------------------------------------------------------------------
  Widget _buildTopHeader() {
    return Container(
      decoration: const BoxDecoration(
        color: Color(0xFF0F172A),
        border: Border(bottom: BorderSide(color: Color(0xFF1E293B))),
      ),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: SafeArea(
        bottom: false,
        child: Row(
          children: [
            // Logo & Titre
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                gradient: const LinearGradient(
                  colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
                ),
                borderRadius: BorderRadius.circular(10),
              ),
              child: const Icon(
                Icons.account_balance_rounded,
                color: Colors.white,
                size: 20,
              ),
            ),
            const SizedBox(width: 12),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  children: [
                    const Text(
                      'Rendez-vous Admin',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                        fontSize: 15,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFF2563EB).withOpacity(0.2),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: const Color(0xFF3B82F6).withOpacity(0.4),
                        ),
                      ),
                      child: const Text(
                        'v1.0 Service Public',
                        style: TextStyle(
                          color: Color(0xFF93C5FD),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
                const Text(
                  'Mairie & Préfecture • Prise de RDV • QR Code',
                  style: TextStyle(color: Color(0xFF94A3B8), fontSize: 11),
                ),
              ],
            ),

            const Spacer(),

            // Sélecteur Mode : App Usager / Guichet Agent
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: const Color(0xFF1E293B),
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Row(
                children: [
                  _buildHeaderTabButton(
                    label: 'App Usager',
                    icon: Icons.smartphone_rounded,
                    isActive: _activeView == 'citizen',
                    activeColor: const Color(0xFF2563EB),
                    onTap: () => setState(() => _activeView = 'citizen'),
                  ),
                  const SizedBox(width: 4),
                  _buildHeaderTabButton(
                    label: 'Guichet Agent',
                    icon: Icons.support_agent_rounded,
                    isActive: _activeView == 'agent',
                    activeColor: const Color(0xFF059669),
                    onTap: () => setState(() => _activeView = 'agent'),
                  ),
                ],
              ),
            ),

            const SizedBox(width: 12),

            // Toggle Plein Écran / Cadre Smartphone (en mode usager)
            if (_activeView == 'citizen')
              IconButton(
                tooltip:
                    _isMobileFrame
                        ? 'Mode Plein Écran'
                        : 'Mode Cadre Smartphone',
                onPressed:
                    () => setState(() => _isMobileFrame = !_isMobileFrame),
                icon: Icon(
                  _isMobileFrame
                      ? Icons.stay_current_portrait_rounded
                      : Icons.desktop_windows_rounded,
                  color:
                      _isMobileFrame
                          ? const Color(0xFF60A5FA)
                          : const Color(0xFF94A3B8),
                  size: 20,
                ),
                style: IconButton.styleFrom(
                  backgroundColor: const Color(0xFF1E293B),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                    side: const BorderSide(color: Color(0xFF334155)),
                  ),
                ),
              ),

            const SizedBox(width: 8),

            // Notifications
            Stack(
              clipBehavior: Clip.none,
              children: [
                IconButton(
                  tooltip: 'Centre de notifications',
                  onPressed: () => _openNotificationCenter(context),
                  icon: const Icon(
                    Icons.notifications_none_rounded,
                    color: Color(0xFFCBD5E1),
                    size: 20,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: const Color(0xFF1E293B),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                      side: const BorderSide(color: Color(0xFF334155)),
                    ),
                  ),
                ),
                if (_notifications.isNotEmpty)
                  Positioned(
                    top: -2,
                    right: -2,
                    child: Container(
                      padding: const EdgeInsets.all(4),
                      decoration: const BoxDecoration(
                        color: Color(0xFFEF4444),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        '${_notifications.length}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 9,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
              ],
            ),

            const SizedBox(width: 8),

            // Bouton Connexion / Profil Dynamique
            if (_currentUser != null)
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E293B),
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: const Color(0xFF334155)),
                ),
                child: Row(
                  children: [
                    CircleAvatar(
                      radius: 12,
                      backgroundColor: const Color(0xFF2563EB),
                      child: Text(
                        _currentUser!.fullName.isNotEmpty
                            ? _currentUser!.fullName
                                .substring(0, 1)
                                .toUpperCase()
                            : 'U',
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 11,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      _currentUser!.fullName,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Se déconnecter',
                      padding: EdgeInsets.zero,
                      constraints: const BoxConstraints(),
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: 16,
                        color: Color(0xFF94A3B8),
                      ),
                      onPressed: () {
                        setState(() => _currentUser = null);
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text('Déconnexion effectuée.'),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              )
            else
              ElevatedButton.icon(
                onPressed: () => _openAuthModal(context),
                icon: const Icon(Icons.login_rounded, size: 16),
                label: const Text(
                  'Connexion',
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeaderTabButton({
    required String label,
    required IconData icon,
    required bool isActive,
    required Color activeColor,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: isActive ? activeColor : Colors.transparent,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(
              icon,
              size: 14,
              color: isActive ? Colors.white : const Color(0xFF94A3B8),
            ),
            const SizedBox(width: 6),
            Text(
              label,
              style: TextStyle(
                color: isActive ? Colors.white : const Color(0xFF94A3B8),
                fontSize: 12,
                fontWeight: isActive ? FontWeight.bold : FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // CONTENEUR VUE USAGER (CADRE SMARTPHONE CENTRÉ)
  // -------------------------------------------------------------------------
  Widget _buildCitizenViewContainer() {
    if (!_isMobileFrame) {
      return Center(
        child: Container(
          constraints: const BoxConstraints(maxWidth: 800),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: const Color(0xFFF8FAFC),
            borderRadius: BorderRadius.circular(20),
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: _buildCitizenPhoneApp(),
          ),
        ),
      );
    }

    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(vertical: 20),
        child: Container(
          width: 400,
          height: 740,
          decoration: BoxDecoration(
            color: const Color(0xFF0F172A),
            borderRadius: BorderRadius.circular(44),
            border: Border.all(color: const Color(0xFF334155), width: 6),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.5),
                blurRadius: 30,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          padding: const EdgeInsets.all(8),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(36),
            child: Column(
              children: [
                // Barre d'état & Dynamic Island
                Container(
                  color: const Color(0xFF0F172A),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 6,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        '09:41',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Container(
                        width: 90,
                        height: 18,
                        decoration: BoxDecoration(
                          color: Colors.black,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: const Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            CircleAvatar(
                              radius: 3,
                              backgroundColor: Color(0xFF1E293B),
                            ),
                            SizedBox(width: 6),
                            CircleAvatar(
                              radius: 2,
                              backgroundColor: Color(0xFF2563EB),
                            ),
                          ],
                        ),
                      ),
                      const Row(
                        children: [
                          Icon(
                            Icons.signal_cellular_4_bar_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.wifi_rounded,
                            size: 12,
                            color: Colors.white,
                          ),
                          SizedBox(width: 4),
                          Icon(
                            Icons.battery_full_rounded,
                            size: 14,
                            color: Color(0xFF10B981),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                // Écran de l'application mobile
                Expanded(child: _buildCitizenPhoneApp()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // APPLICATION MOBILE (DANS LE SMARTPHONE)
  // -------------------------------------------------------------------------
  Widget _buildCitizenPhoneApp() {
    return Scaffold(
      backgroundColor: const Color(0xFFF8FAFC),
      body: IndexedStack(
        index: _activeTab,
        children: [
          _buildServicesTab(),
          _buildAppointmentsTab(),
          _buildProfileTab(),
        ],
      ),

      // BARRE INFÉRIEURE AVEC BOUTON CENTRAL "+ NOUVEAU RDV"
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          border: Border(top: BorderSide(color: Color(0xFFE2E8F0))),
        ),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            _buildNavTabItem(
              icon: Icons.home_rounded,
              label: 'Services',
              isSelected: _activeTab == 0,
              onTap: () => setState(() => _activeTab = 0),
            ),

            // BOUTON CENTRAL FLOTTANT "+ NOUVEAU RDV"
            InkWell(
              onTap: () => _openBookingModal(context),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2563EB), Color(0xFF4F46E5)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      shape: BoxShape.circle,
                      boxShadow: [
                        BoxShadow(
                          color: const Color(0xFF2563EB).withOpacity(0.4),
                          blurRadius: 10,
                          offset: const Offset(0, 4),
                        ),
                      ],
                    ),
                    child: const Icon(
                      Icons.add_rounded,
                      color: Colors.white,
                      size: 24,
                    ),
                  ),
                  const SizedBox(height: 2),
                  const Text(
                    '+ Nouveau RDV',
                    style: TextStyle(
                      color: Color(0xFF2563EB),
                      fontSize: 10,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),

            _buildNavTabItem(
              icon: Icons.calendar_month_rounded,
              label: 'Mes RDV',
              isSelected: _activeTab == 1,
              badgeCount: _appointments.length,
              onTap: () => setState(() => _activeTab = 1),
            ),
            _buildNavTabItem(
              icon: Icons.person_rounded,
              label: 'Profil',
              isSelected: _activeTab == 2,
              onTap: () => setState(() => _activeTab = 2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNavTabItem({
    required IconData icon,
    required String label,
    required bool isSelected,
    required VoidCallback onTap,
    int? badgeCount,
  }) {
    return InkWell(
      onTap: onTap,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              Icon(
                icon,
                color:
                    isSelected
                        ? const Color(0xFF2563EB)
                        : const Color(0xFF64748B),
                size: 22,
              ),
              if (badgeCount != null && badgeCount > 0)
                Positioned(
                  top: -3,
                  right: -6,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 4,
                      vertical: 1,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEF4444),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(
                      '$badgeCount',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 8,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            label,
            style: TextStyle(
              color:
                  isSelected
                      ? const Color(0xFF2563EB)
                      : const Color(0xFF64748B),
              fontSize: 10,
              fontWeight: isSelected ? FontWeight.bold : FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  // -------------------------------------------------------------------------
  // ONGLET 1 : CATALOGUE DES DÉMARCHES
  // -------------------------------------------------------------------------
  Widget _buildServicesTab() {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // Carte d'accueil avec gradient bleu
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF2563EB), Color(0xFF1D4ED8)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(18),
            boxShadow: [
              BoxShadow(
                color: const Color(0xFF2563EB).withOpacity(0.3),
                blurRadius: 12,
                offset: const Offset(0, 4),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.bolt_rounded,
                      size: 12,
                      color: Colors.amberAccent,
                    ),
                    SizedBox(width: 4),
                    Text(
                      'Créneaux ouverts aujourd\'hui',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Prenez rendez-vous en quelques clics',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                'Évitez l\'attente au guichet municipal. Téléchargez votre ticket instantanément.',
                style: TextStyle(
                  color: Colors.white.withOpacity(0.9),
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 14),
              ElevatedButton.icon(
                onPressed: () => _openBookingModal(context),
                icon: const Icon(
                  Icons.add_task_rounded,
                  color: Color(0xFF2563EB),
                  size: 16,
                ),
                label: const Text(
                  'Réserver un créneau',
                  style: TextStyle(
                    color: Color(0xFF2563EB),
                    fontWeight: FontWeight.bold,
                    fontSize: 13,
                  ),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 10,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),

        const SizedBox(height: 20),

        const Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Démarches administratives',
              style: TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            Text(
              '4 Services',
              style: TextStyle(
                fontSize: 11,
                color: Color(0xFF64748B),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),

        ...kServices.map((srv) {
          return Container(
            margin: const EdgeInsets.only(bottom: 10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(color: const Color(0xFFE2E8F0)),
            ),
            child: ListTile(
              contentPadding: const EdgeInsets.symmetric(
                horizontal: 14,
                vertical: 4,
              ),
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: const Color(0xFF2563EB).withOpacity(0.08),
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Icon(srv.icon, color: const Color(0xFF2563EB), size: 20),
              ),
              title: Text(
                srv.title,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 13,
                  color: Color(0xFF0F172A),
                ),
              ),
              subtitle: Text(
                '${srv.category} • Durée : ${srv.duration}',
                style: const TextStyle(fontSize: 11, color: Color(0xFF64748B)),
              ),
              trailing: const Icon(
                Icons.arrow_forward_ios_rounded,
                size: 14,
                color: Color(0xFF94A3B8),
              ),
              onTap: () => _openBookingModal(context, preselectedService: srv),
            ),
          );
        }),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // ONGLET 2 : MES RENDEZ-VOUS & TICKETS QR
  // -------------------------------------------------------------------------
  Widget _buildAppointmentsTab() {
    if (_appointments.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.calendar_today_rounded,
                size: 48,
                color: Color(0xFFCBD5E1),
              ),
              const SizedBox(height: 12),
              const Text(
                'Aucun rendez-vous enregistré',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF64748B),
                  fontSize: 15,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Réservez une démarche pour obtenir votre numéro de ticket et QR Code.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF94A3B8), fontSize: 12),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _openBookingModal(context),
                icon: const Icon(Icons.add_rounded, size: 18),
                label: const Text('Prendre un rendez-vous'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _appointments.length,
      itemBuilder: (ctx, i) {
        final rdv = _appointments[i];
        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF2563EB).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      'Ticket N° ${rdv.ticketNumber}',
                      style: const TextStyle(
                        color: Color(0xFF2563EB),
                        fontWeight: FontWeight.bold,
                        fontSize: 12,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 3,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF10B981).withOpacity(0.12),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      rdv.status,
                      style: const TextStyle(
                        color: Color(0xFF059669),
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                rdv.serviceTitle,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                  color: Color(0xFF0F172A),
                ),
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.person_outline,
                    size: 14,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    'Titulaire : ${rdv.citizenName}',
                    style: const TextStyle(
                      color: Color(0xFF334155),
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.storefront_rounded,
                    size: 14,
                    color: Color(0xFF64748B),
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      '${rdv.agency} (${rdv.counter})',
                      style: const TextStyle(
                        color: Color(0xFF64748B),
                        fontSize: 12,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Row(
                children: [
                  const Icon(
                    Icons.access_time_filled_rounded,
                    size: 14,
                    color: Color(0xFF2563EB),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    '${rdv.date} à ${rdv.time}',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 12,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () => _openTicketDetailModal(context, rdv),
                  icon: const Icon(Icons.qr_code_2_rounded, size: 16),
                  label: const Text('Afficher le QR Code de passage'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: const Color(0xFF2563EB),
                    side: const BorderSide(color: Color(0xFF2563EB)),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  // -------------------------------------------------------------------------
  // ONGLET 3 : PROFIL USAGER
  // -------------------------------------------------------------------------
  Widget _buildProfileTab() {
    if (_currentUser == null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.lock_outline_rounded,
                size: 48,
                color: Color(0xFF94A3B8),
              ),
              const SizedBox(height: 12),
              const Text(
                'Connexion requise',
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              const SizedBox(height: 4),
              const Text(
                'Connectez-vous pour voir vos informations et vos préférences de contact.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: () => _openAuthModal(context),
                icon: const Icon(Icons.login_rounded, size: 16),
                label: const Text('Se connecter / S\'inscrire'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        Center(
          child: Column(
            children: [
              CircleAvatar(
                radius: 32,
                backgroundColor: const Color(0xFF2563EB),
                child: Text(
                  _currentUser!.fullName.isNotEmpty
                      ? _currentUser!.fullName.substring(0, 1).toUpperCase()
                      : 'U',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 24,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _currentUser!.fullName,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              Text(
                _currentUser!.email,
                style: const TextStyle(color: Color(0xFF64748B), fontSize: 12),
              ),
            ],
          ),
        ),
        const SizedBox(height: 20),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: const Color(0xFFE2E8F0)),
          ),
          child: Column(
            children: [
              ListTile(
                leading: const Icon(
                  Icons.phone_outlined,
                  color: Color(0xFF2563EB),
                ),
                title: const Text(
                  'Numéro de contact',
                  style: TextStyle(fontSize: 13),
                ),
                subtitle: Text(
                  _currentUser!.phone,
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.shield_outlined,
                  color: Color(0xFF2563EB),
                ),
                title: const Text(
                  'Type de compte',
                  style: TextStyle(fontSize: 13),
                ),
                subtitle: Text(
                  _currentUser!.role == 'agent'
                      ? 'Agent de Guichet'
                      : 'Citoyen / Usager',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              const Divider(height: 1),
              ListTile(
                leading: const Icon(
                  Icons.notifications_active_outlined,
                  color: Color(0xFF2563EB),
                ),
                title: const Text(
                  'Rappels par SMS & Email',
                  style: TextStyle(fontSize: 13),
                ),
                trailing: const Icon(
                  Icons.check_circle_rounded,
                  color: Color(0xFF10B981),
                  size: 20,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // -------------------------------------------------------------------------
  // ESPACE GUICHET AGENT (TABLEAU DE BORD AGENT)
  // -------------------------------------------------------------------------
  Widget _buildAgentDashboard() {
    return Center(
      child: Container(
        constraints: const BoxConstraints(maxWidth: 900),
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: const Color(0xFF0F172A),
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFF334155)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'POSTE DE CONTRÔLE GUICHET 01',
                          style: TextStyle(
                            color: Color(0xFF94A3B8),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Appel des citoyens & Scan QR Code',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Mairie Centrale • File d\'attente active (${_appointments.length} inscrits)',
                          style: const TextStyle(
                            color: Color(0xFF64748B),
                            fontSize: 12,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 20,
                      vertical: 12,
                    ),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1E293B),
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: const Color(0xFF3B82F6)),
                    ),
                    child: Column(
                      children: [
                        const Text(
                          'TICKET EN COURS',
                          style: TextStyle(
                            color: Color(0xFF93C5FD),
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        Text(
                          _currentCallingTicket,
                          style: const TextStyle(
                            color: Colors.amberAccent,
                            fontSize: 28,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            const Text(
              'File d\'attente des usagers',
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 10),

            Expanded(
              child:
                  _appointments.isEmpty
                      ? Center(
                        child: Container(
                          padding: const EdgeInsets.all(24),
                          decoration: BoxDecoration(
                            color: const Color(0xFF1E293B),
                            borderRadius: BorderRadius.circular(16),
                            border: Border.all(color: const Color(0xFF334155)),
                          ),
                          child: const Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.done_all_rounded,
                                size: 48,
                                color: Color(0xFF10B981),
                              ),
                              SizedBox(height: 12),
                              Text(
                                'Aucun usager en attente pour le moment.',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'Les nouveaux tickets réservés apparaîtront ici en temps réel.',
                                style: TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),
                      )
                      : ListView.builder(
                        itemCount: _appointments.length,
                        itemBuilder: (ctx, i) {
                          final item = _appointments[i];
                          return Container(
                            margin: const EdgeInsets.only(bottom: 10),
                            decoration: BoxDecoration(
                              color: const Color(0xFF1E293B),
                              borderRadius: BorderRadius.circular(14),
                              border: Border.all(
                                color: const Color(0xFF334155),
                              ),
                            ),
                            child: ListTile(
                              leading: CircleAvatar(
                                backgroundColor: const Color(0xFF2563EB),
                                child: Text(
                                  item.ticketNumber.isNotEmpty
                                      ? item.ticketNumber.substring(0, 1)
                                      : 'T',
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                              title: Text(
                                'Ticket ${item.ticketNumber} • ${item.citizenName}',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              subtitle: Text(
                                '${item.serviceTitle} • Heure : ${item.time}',
                                style: const TextStyle(
                                  color: Color(0xFF94A3B8),
                                  fontSize: 12,
                                ),
                              ),
                              trailing: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: () {
                                      setState(
                                        () =>
                                            _currentCallingTicket =
                                                item.ticketNumber,
                                      );
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          backgroundColor: const Color(
                                            0xFF2563EB,
                                          ),
                                          content: Text(
                                            'Appel vocal du ticket ${item.ticketNumber} au Guichet 01 !',
                                          ),
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.volume_up_rounded,
                                      size: 16,
                                    ),
                                    label: const Text('Appeler'),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: const Color(0xFF2563EB),
                                      foregroundColor: Colors.white,
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 8,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton(
                                    tooltip: 'Valider le passage',
                                    icon: const Icon(
                                      Icons.check_circle_outline_rounded,
                                      color: Color(0xFF10B981),
                                    ),
                                    onPressed: () {
                                      setState(() {
                                        item.status = 'Terminé';
                                      });
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        SnackBar(
                                          content: Text(
                                            'Ticket ${item.ticketNumber} traité avec succès.',
                                          ),
                                        ),
                                      );
                                    },
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
            ),
          ],
        ),
      ),
    );
  }

  // -------------------------------------------------------------------------
  // GESTIONNAIRES D'OUVERTURE DES MODALS
  // -------------------------------------------------------------------------
  void _openBookingModal(
    BuildContext context, {
    ServiceItem? preselectedService,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder:
          (ctx) => BookingFlowSheet(
            preselectedService: preselectedService,
            currentUserName: _currentUser?.fullName,
            currentUserPhone: _currentUser?.phone,
            onConfirmed: (newRdv) {
              _addNewAppointment(newRdv);
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: const Color(0xFF2563EB),
                  content: Text(
                    'Rendez-vous validé ! Ticket N° ${newRdv.ticketNumber}',
                  ),
                ),
              );
            },
          ),
    );
  }

  void _openTicketDetailModal(BuildContext context, AppointmentRecord rdv) {
    showDialog(
      context: context,
      builder: (ctx) => TicketQrDialog(appointment: rdv),
    );
  }

  void _openAuthModal(BuildContext context) {
    showDialog(
      context: context,
      builder:
          (ctx) => AuthDialog(
            onLogin: (user) {
              setState(() {
                _currentUser = user;
                if (user.role == 'agent') _activeView = 'agent';
              });
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  backgroundColor: const Color(0xFF10B981),
                  content: Text('Bienvenue ${user.fullName} !'),
                ),
              );
            },
          ),
    );
  }

  void _openNotificationCenter(BuildContext context) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) {
        return Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Row(
                children: [
                  Icon(
                    Icons.notifications_active_rounded,
                    color: Color(0xFF2563EB),
                  ),
                  SizedBox(width: 8),
                  Text(
                    'Centre de notifications',
                    style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                  ),
                ],
              ),
              const Divider(height: 20),
              ..._notifications.map(
                (msg) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Icon(
                        Icons.circle,
                        size: 8,
                        color: Color(0xFF2563EB),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(msg, style: const TextStyle(fontSize: 13)),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

// ---------------------------------------------------------------------------
// MODAL TUNNEL DE RÉSERVATION DYNAMIQUE
// ---------------------------------------------------------------------------
class BookingFlowSheet extends StatefulWidget {
  final ServiceItem? preselectedService;
  final String? currentUserName;
  final String? currentUserPhone;
  final Function(AppointmentRecord) onConfirmed;

  const BookingFlowSheet({
    super.key,
    this.preselectedService,
    this.currentUserName,
    this.currentUserPhone,
    required this.onConfirmed,
  });

  @override
  State<BookingFlowSheet> createState() => _BookingFlowSheetState();
}

class _BookingFlowSheetState extends State<BookingFlowSheet> {
  late ServiceItem _service;
  String _selectedAgency = 'Mairie Centrale - Guichet Principal';
  String _selectedDate = '18 Août 2026';
  String _selectedTime = '10:00';
  late TextEditingController _nameCtrl;
  late TextEditingController _phoneCtrl;

  final List<String> _slots = [
    '08:30',
    '09:15',
    '10:00',
    '10:45',
    '11:30',
    '14:00',
    '14:45',
    '15:30',
  ];

  @override
  void initState() {
    super.initState();
    _service = widget.preselectedService ?? kServices[0];
    _nameCtrl = TextEditingController(text: widget.currentUserName ?? '');
    _phoneCtrl = TextEditingController(text: widget.currentUserPhone ?? '');
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 20,
        bottom: MediaQuery.of(context).viewInsets.bottom + 20,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Prendre un Rendez-vous',
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                ),
                IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () => Navigator.pop(context),
                ),
              ],
            ),
            const Divider(),

            const Text(
              '1. Démarche administrative',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                border: Border.all(color: const Color(0xFFCBD5E1)),
                borderRadius: BorderRadius.circular(10),
              ),
              child: DropdownButtonHideUnderline(
                child: DropdownButton<ServiceItem>(
                  isExpanded: true,
                  value: _service,
                  items:
                      kServices.map((s) {
                        return DropdownMenuItem(
                          value: s,
                          child: Text(
                            s.title,
                            style: const TextStyle(fontSize: 13),
                          ),
                        );
                      }).toList(),
                  onChanged: (v) {
                    if (v != null) setState(() => _service = v);
                  },
                ),
              ),
            ),
            const SizedBox(height: 14),

            const Text(
              '2. Horaire du rendez-vous',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 6),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              children:
                  _slots.map((s) {
                    final isSel = _selectedTime == s;
                    return ChoiceChip(
                      label: Text(
                        s,
                        style: TextStyle(
                          color: isSel ? Colors.white : Colors.black87,
                          fontSize: 12,
                        ),
                      ),
                      selected: isSel,
                      selectedColor: const Color(0xFF2563EB),
                      onSelected: (sel) {
                        if (sel) setState(() => _selectedTime = s);
                      },
                    );
                  }).toList(),
            ),
            const SizedBox(height: 14),

            const Text(
              '3. Vos coordonnées',
              style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
            ),
            const SizedBox(height: 6),
            TextField(
              controller: _nameCtrl,
              decoration: InputDecoration(
                labelText: 'Votre Nom & Prénom',
                hintText: 'Entrez votre nom complet',
                prefixIcon: const Icon(Icons.person_outline),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(
                labelText: 'Numéro de téléphone',
                hintText: 'Ex: 034 00 000 00',
                prefixIcon: const Icon(Icons.phone_outlined),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 10,
                ),
              ),
            ),
            const SizedBox(height: 18),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton.icon(
                onPressed: () {
                  final enteredName =
                      _nameCtrl.text.trim().isNotEmpty
                          ? _nameCtrl.text.trim()
                          : 'Citoyen';
                  final enteredPhone =
                      _phoneCtrl.text.trim().isNotEmpty
                          ? _phoneCtrl.text.trim()
                          : 'Non renseigné';
                  final ticketNo =
                      'T-${(100 + (enteredName.hashCode % 800)).abs()}';

                  final rdv = AppointmentRecord(
                    id:
                        'RDV-${DateTime.now().millisecondsSinceEpoch.toString().substring(8)}',
                    ticketNumber: ticketNo,
                    serviceTitle: _service.title,
                    agency: _selectedAgency,
                    counter: _service.defaultCounter,
                    citizenName: enteredName,
                    citizenPhone: enteredPhone,
                    date: _selectedDate,
                    time: _selectedTime,
                    status: 'Confirmé',
                  );

                  Navigator.pop(context);
                  widget.onConfirmed(rdv);
                },
                icon: const Icon(Icons.check_circle_rounded),
                label: const Text('Confirmer et obtenir le Ticket QR'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF2563EB),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ---------------------------------------------------------------------------
// MODAL TICKET OFFICIEL ET QR CODE
// ---------------------------------------------------------------------------
class TicketQrDialog extends StatelessWidget {
  final AppointmentRecord appointment;

  const TicketQrDialog({super.key, required this.appointment});

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text(
              'TICKET OFFICIEL DE GUICHET',
              style: TextStyle(
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2,
                color: Color(0xFF64748B),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              appointment.ticketNumber,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.w900,
                color: Color(0xFF2563EB),
              ),
            ),
            Text(
              appointment.serviceTitle,
              textAlign: TextAlign.center,
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
            const SizedBox(height: 14),

            // Dessin vectoriel du QR Code
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 2),
              ),
              child: CustomPaint(
                size: const Size(130, 130),
                painter: SimpleQrPainter(),
              ),
            ),
            const SizedBox(height: 14),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFFF1F5F9),
                borderRadius: BorderRadius.circular(10),
              ),
              child: Column(
                children: [
                  Text(
                    'Titulaire : ${appointment.citizenName}',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    'Créneau : ${appointment.time} • ${appointment.counter}',
                    style: const TextStyle(
                      fontSize: 11,
                      color: Color(0xFF64748B),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ElevatedButton(
              onPressed: () => Navigator.pop(context),
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF0F172A),
                foregroundColor: Colors.white,
              ),
              child: const Text('Fermer'),
            ),
          ],
        ),
      ),
    );
  }
}

class SimpleQrPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..color = const Color(0xFF0F172A);
    final bgPaint = Paint()..color = Colors.white;
    canvas.drawRect(Rect.fromLTWH(0, 0, size.width, size.height), bgPaint);

    final step = size.width / 7;
    _drawBox(canvas, paint, 0, 0, step * 2.5);
    _drawBox(canvas, paint, size.width - step * 2.5, 0, step * 2.5);
    _drawBox(canvas, paint, 0, size.height - step * 2.5, step * 2.5);

    canvas.drawRect(Rect.fromLTWH(step * 3, step * 3, step, step), paint);
    canvas.drawRect(
      Rect.fromLTWH(step * 4.2, step * 3.2, step * 0.8, step * 0.8),
      paint,
    );
  }

  void _drawBox(Canvas canvas, Paint p, double x, double y, double s) {
    canvas.drawRect(Rect.fromLTWH(x, y, s, s), p);
    canvas.drawRect(
      Rect.fromLTWH(x + 4, y + 4, s - 8, s - 8),
      Paint()..color = Colors.white,
    );
    canvas.drawRect(Rect.fromLTWH(x + 8, y + 8, s - 16, s - 16), p);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

// ---------------------------------------------------------------------------
// DIALOGUE DE CONNEXION / INSCRIPTION FORMULAIRE
// ---------------------------------------------------------------------------
class AuthDialog extends StatefulWidget {
  final Function(UserProfile) onLogin;

  const AuthDialog({super.key, required this.onLogin});

  @override
  State<AuthDialog> createState() => _AuthDialogState();
}

class _AuthDialogState extends State<AuthDialog> {
  bool _isRegister = false;
  String _selectedRole = 'citizen'; // 'citizen' ou 'agent'

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      child: Container(
        constraints: const BoxConstraints(maxWidth: 400),
        padding: const EdgeInsets.all(24.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    _isRegister ? 'Créer un compte' : 'Connexion',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 18,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.close),
                    onPressed: () => Navigator.pop(context),
                  ),
                ],
              ),
              const Divider(height: 20),

              const Text(
                'Vous êtes :',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 6),
              Row(
                children: [
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Citoyen / Usager')),
                      selected: _selectedRole == 'citizen',
                      selectedColor: const Color(0xFF2563EB),
                      labelStyle: TextStyle(
                        color:
                            _selectedRole == 'citizen'
                                ? Colors.white
                                : Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      onSelected:
                          (val) => setState(() => _selectedRole = 'citizen'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: ChoiceChip(
                      label: const Center(child: Text('Agent Guichet')),
                      selected: _selectedRole == 'agent',
                      selectedColor: const Color(0xFF059669),
                      labelStyle: TextStyle(
                        color:
                            _selectedRole == 'agent'
                                ? Colors.white
                                : Colors.black87,
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      onSelected:
                          (val) => setState(() => _selectedRole = 'agent'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: 'Votre Nom & Prénom',
                  hintText: 'Ex: Jean Ravelo',
                  prefixIcon: const Icon(Icons.person_outline),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _emailController,
                keyboardType: TextInputType.emailAddress,
                decoration: InputDecoration(
                  labelText: 'Adresse Email',
                  hintText: 'jean@exemple.fr',
                  prefixIcon: const Icon(Icons.email_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 12),

              TextField(
                controller: _phoneController,
                keyboardType: TextInputType.phone,
                decoration: InputDecoration(
                  labelText: 'Numéro de téléphone',
                  hintText: '034 00 000 00',
                  prefixIcon: const Icon(Icons.phone_outlined),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 12,
                  ),
                ),
              ),
              const SizedBox(height: 20),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () {
                    final enteredName =
                        _nameController.text.trim().isNotEmpty
                            ? _nameController.text.trim()
                            : (_selectedRole == 'agent'
                                ? 'Agent Guichet'
                                : 'Citoyen');

                    final enteredEmail =
                        _emailController.text.trim().isNotEmpty
                            ? _emailController.text.trim()
                            : 'contact@exemple.fr';

                    final enteredPhone =
                        _phoneController.text.trim().isNotEmpty
                            ? _phoneController.text.trim()
                            : '034 00 000 00';

                    final newUser = UserProfile(
                      id: 'usr-${DateTime.now().millisecondsSinceEpoch}',
                      fullName: enteredName,
                      email: enteredEmail,
                      phone: enteredPhone,
                      role: _selectedRole,
                    );

                    Navigator.pop(context);
                    widget.onLogin(newUser);
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                        _selectedRole == 'agent'
                            ? const Color(0xFF059669)
                            : const Color(0xFF2563EB),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    _isRegister ? 'Créer mon profil' : 'Valider la connexion',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ),
              const SizedBox(height: 10),

              Center(
                child: TextButton(
                  onPressed: () => setState(() => _isRegister = !_isRegister),
                  child: Text(
                    _isRegister
                        ? 'Déjà un compte ? Se connecter'
                        : 'Pas de compte ? S\'inscrire',
                    style: const TextStyle(
                      fontSize: 12,
                      color: Color(0xFF2563EB),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
