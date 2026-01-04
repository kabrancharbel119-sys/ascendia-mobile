import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/ascendia_theme.dart';
import '../../../../core/services/storage_service.dart';

class BetaInfoScreen extends StatefulWidget {
  const BetaInfoScreen({Key? key}) : super(key: key);

  @override
  State<BetaInfoScreen> createState() => _BetaInfoScreenState();
}

class _BetaInfoScreenState extends State<BetaInfoScreen> {
  bool _showLiberte = false;
  bool _showObservation = false;
  bool _showRemerciement = false;

  Future<void> _acceptAndContinue(BuildContext context) async {
    await StorageService().setBetaInfoSeen(true);
    
    if (context.mounted) {
      context.go('/dashboard');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Column(
          children: [
            // Header avec logo simple
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 40, horizontal: 24),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [AscendiaTheme.primaryGreen, AscendiaTheme.primaryGreen.withOpacity(0.8)],
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                ),
              ),
              child: Column(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    width: 225,
                    height: 225,
                  ),
                  const SizedBox(height: 24),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.orange,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'VERSION BÊTA',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.5,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            // Contenu scrollable
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildSection(
                      icon: Icons.waving_hand,
                      iconColor: Colors.orange,
                      title: 'Bienvenue dans la bêta !',
                      content: 'Vous faites partie des premiers utilisateurs à tester Ascendia. '
                          'Cette version permet d\'évaluer l\'expérience avant l\'activation des paiements réels.',
                    ),

                    const SizedBox(height: 24),

                    _buildSection(
                      icon: Icons.account_balance_wallet,
                      iconColor: Colors.blue,
                      title: 'Paiements 100% simulés',
                      content: 'Aucune transaction financière réelle n\'est effectuée. '
                          'Aucun débit Mobile Money n\'a lieu. '
                          'Les dépôts et retraits sont entièrement fictifs.',
                    ),

                    const SizedBox(height: 24),

                    _buildSection(
                      icon: Icons.lightbulb,
                      iconColor: AscendiaTheme.primaryGreen,
                      title: 'Comment fonctionne Ascendia ?',
                      content: '• Choisissez un objectif d\'achat\n'
                          '• Déposez à votre rythme (aucun minimum)\n'
                          '• 50% de chaque dépôt est automatiquement engagé\n'
                          '• Atteignez 100% pour débloquer l\'achat',
                    ),

                    const SizedBox(height: 24),

                    // Section Engagement - ADOUCIE
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.amber[50],
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: Colors.amber[200]!, width: 1),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(Icons.lock_outline, color: Colors.amber[800], size: 24),
                              const SizedBox(width: 12),
                              const Expanded(
                                child: Text(
                                  'Fonds engagés (50%)',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            '• Les fonds engagés deviennent non récupérables\n'
                            '• Ils ne peuvent pas être retirés\n'
                            '• Seule la part disponible peut être retirée',
                            style: TextStyle(
                              fontSize: 14,
                              height: 1.6,
                            ),
                          ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 24),

                    // Section Liberté - PLIABLE
                    _buildExpandableSection(
                      isExpanded: _showLiberte,
                      onTap: () => setState(() => _showLiberte = !_showLiberte),
                      icon: Icons.favorite_outline,
                      iconColor: Colors.pink,
                      title: 'Vous restez libre',
                      content: '• Aucun montant minimum\n'
                          '• Aucune fréquence imposée\n'
                          '• Aucune pénalité d\'inactivité\n'
                          '• Vous gérez votre rythme',
                    ),

                    const SizedBox(height: 16),

                    // Section Observation - PLIABLE
                    _buildExpandableSection(
                      isExpanded: _showObservation,
                      onTap: () => setState(() => _showObservation = !_showObservation),
                      icon: Icons.analytics_outlined,
                      iconColor: Colors.blue,
                      title: 'Ce qu\'on observe',
                      content: 'Pendant la bêta, nous analysons :\n'
                          '• La compréhension du modèle\n'
                          '• La régularité des dépôts\n'
                          '• L\'acceptation de l\'engagement\n'
                          '• Les abandons éventuels',
                    ),

                    const SizedBox(height: 16),

                    // Section Remerciement - PLIABLE
                    _buildExpandableSection(
                      isExpanded: _showRemerciement,
                      onTap: () => setState(() => _showRemerciement = !_showRemerciement),
                      icon: Icons.emoji_events_outlined,
                      iconColor: AscendiaTheme.accentGold,
                      title: 'Merci de participer !',
                      content: 'Votre utilisation nous aide à construire une plateforme plus claire et plus responsable.',
                    ),

                    const SizedBox(height: 32),
                  ],
                ),
              ),
            ),

            Container(
              padding: const EdgeInsets.all(24),
              decoration: BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, -2),
                  ),
                ],
              ),
              child: Column(
                children: [
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () => _acceptAndContinue(context),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AscendiaTheme.primaryGreen,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12),
                        ),
                      ),
                      child: const Text(
                        'J\'ai compris, commencer',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Text(
                    'En continuant, vous acceptez les conditions de la version bêta',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSection({
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: iconColor.withOpacity(0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: iconColor, size: 24),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                content,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Colors.black87,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildExpandableSection({
    required bool isExpanded,
    required VoidCallback onTap,
    required IconData icon,
    required Color iconColor,
    required String title,
    required String content,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.grey[50],
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: Colors.grey[200]!),
        ),
        child: Column(
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: BoxDecoration(
                    color: iconColor.withOpacity(0.1),
                    borderRadius: BorderRadius.circular(6),
                  ),
                  child: Icon(icon, color: iconColor, size: 20),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
                Icon(
                  isExpanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                  color: Colors.grey[600],
                ),
              ],
            ),
            if (isExpanded) ...[
              const SizedBox(height: 12),
              Text(
                content,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.5,
                  color: Colors.black87,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
