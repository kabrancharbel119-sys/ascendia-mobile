import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/theme/ascendia_theme.dart';
import '../../../../core/services/health_service.dart';
import '../../../../core/services/wallet_service.dart';
import '../../../../core/services/goals_service.dart';
import '../../../../core/services/storage_service.dart';

class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  bool _isApiConnected = false;
  bool _isLoadingApi = true;
  bool _isLoadingWallet = true;
  bool _isLoadingGoal = true;
  
  int _availableBalance = 0;
  int _lockedBalance = 0;
  int _totalBalance = 0;

  Map<String, dynamic>? _activeGoal;

  String? _userId;
  String? _userName;

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final userId = await StorageService().getUserId();
    final userName = await StorageService().getUserName();
    
    if (userId == null) {
      if (mounted) {
        context.go('/login');
      }
      return;
    }
    
    setState(() {
      _userId = userId;
      _userName = userName;
    });
    
    _checkApiConnection();
    _loadWallet();
    _loadActiveGoal();
  }

  Future<void> _logout() async {
    await StorageService().logout();
    if (mounted) {
      context.go('/login');
    }
  }

  Future<void> _checkApiConnection() async {
    try {
      final health = await HealthService().checkHealth();
      setState(() {
        _isApiConnected = health['status'] == 'ok';
        _isLoadingApi = false;
      });
    } catch (e) {
      setState(() {
        _isApiConnected = false;
        _isLoadingApi = false;
      });
    }
  }

  Future<void> _loadWallet() async {
    if (_userId == null) return;
    
    try {
      final walletData = await WalletService().getWallet(_userId!);
      setState(() {
        _availableBalance = (walletData['available_balance'] ?? 0).toInt();
        _lockedBalance = (walletData['locked_balance'] ?? 0).toInt();
        _totalBalance = (walletData['total_balance'] ?? 0).toInt();
        _isLoadingWallet = false;
      });
    } catch (e) {
      print('Erreur wallet: $e');
      setState(() {
        _isLoadingWallet = false;
      });
    }
  }

  Future<void> _loadActiveGoal() async {
    if (_userId == null) return;
    
    try {
      final goal = await GoalsService().getActiveGoal(_userId!);
      setState(() {
        _activeGoal = goal;
        _isLoadingGoal = false;
      });
    } catch (e) {
      print('Erreur goal: $e');
      setState(() {
        _isLoadingGoal = false;
      });
    }
  }

  String _formatAmount(int amount) {
    return amount.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]} ',
    );
  }

  double _getProgressPercentage() {
    if (_activeGoal == null) return 0;
    final target = double.parse(_activeGoal!['target_amount_xof'].toString());
    final paid = double.parse(_activeGoal!['paid_amount_xof'].toString());
    if (target == 0) return 0;
    return (paid / target * 100).clamp(0, 100);
  }

  @override
  Widget build(BuildContext context) {
    if (_userId == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      backgroundColor: AscendiaTheme.background,
      appBar: AppBar(
  backgroundColor: AscendiaTheme.primaryGreen,
  elevation: 0,
  centerTitle: true,
  title: Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Image.asset(
        'assets/images/logo.png',
        width: 225,
        height: 225,
      ),
      const SizedBox(width: 12),
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Mon Espace',
            style: TextStyle(
              color: Colors.white,
              fontSize: 20,
              fontWeight: FontWeight.w600,
            ),
          ),
          if (_userName != null)
            Text(
              _userName!,
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 12,
              ),
            ),
        ],
      ),
    ],
  ),
  actions: [
  IconButton(
    icon: const Icon(Icons.admin_panel_settings, color: Colors.white),
    onPressed: () {
      context.push('/admin/metrics');
    },
  ),
  IconButton(
    icon: const Icon(Icons.logout, color: Colors.white),
    onPressed: () {
      showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('Déconnexion'),
            content: const Text('Voulez-vous vraiment vous déconnecter ?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: const Text('Annuler'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  _logout();
                },
                child: const Text(
                  'Déconnexion',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          ),
        );
      },
    ),
  ],
),
      body: RefreshIndicator(
        onRefresh: () async {
          await _checkApiConnection();
          await _loadWallet();
          await _loadActiveGoal();
        },
        child: Column(
          children: [
            // 🔶 BANDEAU MODE BÊTA
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Colors.orange[700]!, Colors.orange[500]!],
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                ),
                boxShadow: [
                  BoxShadow(
                    color: Colors.orange.withOpacity(0.3),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.science,
                    color: Colors.white,
                    size: 20,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'MODE BÊTA',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          'Paiements simulés • Aucun argent réel',
                          style: TextStyle(
                            color: Colors.white.withOpacity(0.9),
                            fontSize: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Icon(
                    Icons.info_outline,
                    color: Colors.white.withOpacity(0.8),
                    size: 18,
                  ),
                ],
              ),
            ),
            
            // CONTENU PRINCIPAL
            Expanded(
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Status API
                    if (_isLoadingApi)
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.grey[200],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            const SizedBox(
                              width: 16,
                              height: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            ),
                            const SizedBox(width: 12),
                            const Text('Connexion à l\'API...'),
                          ],
                        ),
                      )
                    else
                      Container(
                        padding: const EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: _isApiConnected ? Colors.green[50] : Colors.red[50],
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              _isApiConnected ? Icons.check_circle : Icons.error,
                              color: _isApiConnected ? Colors.green : Colors.red,
                              size: 20,
                            ),
                            const SizedBox(width: 12),
                            Text(
                              _isApiConnected 
                                ? 'Ascendia API fonctionne !' 
                                : 'Erreur de connexion',
                              style: TextStyle(
                                color: _isApiConnected ? Colors.green[700] : Colors.red[700],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ),
                    
                    const SizedBox(height: 24),

                    // Carte Wallet
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [AscendiaTheme.primaryGreen, Color(0xFF0D2E22)],
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                        ),
                        borderRadius: BorderRadius.circular(12),
                        boxShadow: [
                          BoxShadow(
                            color: AscendiaTheme.primaryGreen.withOpacity(0.3),
                            blurRadius: 20,
                            offset: const Offset(0, 10),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Mon Portefeuille',
                            style: TextStyle(
                              color: Colors.white70,
                              fontSize: 14,
                            ),
                          ),
                          const SizedBox(height: 12),
                          _isLoadingWallet
                              ? const Center(
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                  ),
                                )
                              : Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${_formatAmount(_totalBalance)} FCFA',
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 32,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Disponible',
                                                style: TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${_formatAmount(_availableBalance)} FCFA',
                                                style: const TextStyle(
                                                  color: Colors.white,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              const Text(
                                                'Engagé',
                                                style: TextStyle(
                                                  color: Colors.white70,
                                                  fontSize: 12,
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${_formatAmount(_lockedBalance)} FCFA',
                                                style: const TextStyle(
                                                  color: AscendiaTheme.accentGold,
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 32),

                    // Actions rapides - CONDITIONNEL SELON PROGRESSION
                    if (_activeGoal != null && _getProgressPercentage() >= 100) ...[
                      // Bouton Acheter (quand 100%)
                      SizedBox(
                        width: double.infinity,
                        child: ElevatedButton(
                          onPressed: () async {
                            final confirm = await showDialog<bool>(
                              context: context,
                              builder: (context) => AlertDialog(
                                title: const Text('🎉 Félicitations !'),
                                content: Text(
                                  'Vous avez atteint 100% de votre objectif !\n\n'
                                  'Produit : ${_activeGoal!['product_model']?['product']?['name']}\n'
                                  'Modèle : ${_activeGoal!['product_model']?['model_name']}\n\n'
                                  'Voulez-vous finaliser l\'achat ?',
                                ),
                                actions: [
                                  TextButton(
                                    onPressed: () => Navigator.pop(context, false),
                                    child: const Text('Annuler'),
                                  ),
                                  ElevatedButton(
                                    onPressed: () => Navigator.pop(context, true),
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: AscendiaTheme.primaryGreen,
                                    ),
                                    child: const Text(
                                      'Confirmer l\'achat',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ),
                                ],
                              ),
                            );

                            if (confirm == true) {
                              try {
                                await GoalsService().unlock(_activeGoal!['id']);
                                
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('🎉 Achat confirmé ! Livraison en cours...'),
                                      backgroundColor: Colors.green,
                                      duration: Duration(seconds: 3),
                                    ),
                                  );

                                  _loadWallet();
                                  _loadActiveGoal();
                                }
                              } catch (e) {
                                if (mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      content: Text('Erreur: ${e.toString().replaceAll('Exception: ', '')}'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                }
                              }
                            }
                          },
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AscendiaTheme.accentGold,
                            padding: const EdgeInsets.symmetric(vertical: 20),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: const Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              Icon(Icons.shopping_bag, color: Colors.white, size: 28),
                              SizedBox(width: 12),
                              Text(
                                'Acheter maintenant 🎉',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 18,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ] else ...[
                      // Boutons normaux (Déposer/Retirer)
                      Row(
                        children: [
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.add_circle_outline,
                              label: 'Déposer',
                              onTap: () async {
                                if (_activeGoal != null) {
                                  final result = await context.push(
                                    '/deposit?userId=$_userId&goalId=${_activeGoal!['id']}',
                                  );
                                  if (result == true) {
                                    _loadWallet();
                                    _loadActiveGoal();
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Créez d\'abord un objectif'),
                                      backgroundColor: Colors.orange,
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: _buildActionButton(
                              icon: Icons.remove_circle_outline,
                              label: 'Retirer',
                              onTap: () async {
                                if (_activeGoal != null) {
                                  final result = await context.push(
                                    '/withdraw?userId=$_userId&goalId=${_activeGoal!['id']}&availableBalance=$_availableBalance',
                                  );
                                  if (result == true) {
                                    _loadWallet();
                                    _loadActiveGoal();
                                  }
                                } else {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Créez d\'abord un objectif'),
                                      backgroundColor: Colors.orange,
                                    ),
                                  );
                                }
                              },
                            ),
                          ),
                        ],
                      ),
                    ],

                    const SizedBox(height: 16),

                    // Bouton Historique + Nouvel Objectif
                    Row(
                      children: [
                        Expanded(
                          child: _buildActionButton(
                            icon: Icons.history,
                            label: 'Historique',
                            onTap: () {
                              context.push('/history');
                            },
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: _buildActionButton(
                            icon: Icons.flag_outlined,
                            label: 'Nouvel Objectif',
                            onTap: () async {
                              await context.push('/goals/create');
                              _loadActiveGoal();
                            },
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 32),

                    // Mon Objectif Actif
                    const Text(
                      'Mon Objectif',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AscendiaTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    _isLoadingGoal
                        ? const Center(child: CircularProgressIndicator())
                        : _activeGoal == null
                            ? Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey[200]!),
                                ),
                                child: const Center(
                                  child: Column(
                                    children: [
                                      Icon(
                                        Icons.flag_outlined,
                                        size: 48,
                                        color: Colors.grey,
                                      ),
                                      SizedBox(height: 12),
                                      Text(
                                        'Aucun objectif actif',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 16,
                                        ),
                                      ),
                                      SizedBox(height: 8),
                                      Text(
                                        'Créez votre premier objectif',
                                        style: TextStyle(
                                          color: Colors.grey,
                                          fontSize: 14,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : Container(
                                padding: const EdgeInsets.all(20),
                                decoration: BoxDecoration(
                                  color: Colors.white,
                                  borderRadius: BorderRadius.circular(12),
                                  border: Border.all(color: Colors.grey[200]!),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.kitchen,
                                          color: AscendiaTheme.primaryGreen,
                                          size: 32,
                                        ),
                                        const SizedBox(width: 12),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                _activeGoal!['product_model']?['product']?['name'] ?? 'Produit',
                                                style: const TextStyle(
                                                  fontSize: 16,
                                                  fontWeight: FontWeight.bold,
                                                ),
                                              ),
                                              Text(
                                                _activeGoal!['product_model']?['model_name'] ?? '',
                                                style: TextStyle(
                                                  fontSize: 14,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    
                                    // Barre de progression
                                    Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                          children: [
                                            Text(
                                              '${_getProgressPercentage().toStringAsFixed(0)}%',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.w600,
                                                color: AscendiaTheme.primaryGreen,
                                              ),
                                            ),
                                            Text(
                                              '${_formatAmount(int.parse(_activeGoal!['target_amount_xof'].toString().split('.')[0]))} FCFA',
                                              style: const TextStyle(
                                                fontSize: 14,
                                                fontWeight: FontWeight.bold,
                                                color: AscendiaTheme.accentGold,
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 8),
                                        ClipRRect(
                                          borderRadius: BorderRadius.circular(8),
                                          child: LinearProgressIndicator(
                                            value: _getProgressPercentage() / 100,
                                            backgroundColor: Colors.grey[200],
                                            valueColor: const AlwaysStoppedAnimation<Color>(
                                              AscendiaTheme.primaryGreen,
                                            ),
                                            minHeight: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                    
                                    const SizedBox(height: 16),
                                    
                                    // Détails
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Versé',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${_formatAmount(int.parse(_activeGoal!['paid_amount_xof'].toString().split('.')[0]))} FCFA',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment: CrossAxisAlignment.start,
                                            children: [
                                              Text(
                                                'Bloqué',
                                                style: TextStyle(
                                                  fontSize: 12,
                                                  color: Colors.grey[600],
                                                ),
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${_formatAmount(int.parse(_activeGoal!['locked_amount_xof'].toString().split('.')[0]))} FCFA',
                                                style: const TextStyle(
                                                  fontSize: 14,
                                                  fontWeight: FontWeight.w600,
                                                  color: AscendiaTheme.accentGold,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AscendiaTheme.primaryGreen),
        ),
        child: Column(
          children: [
            Icon(icon, color: AscendiaTheme.primaryGreen, size: 28),
            const SizedBox(height: 8),
            Text(
              label,
              style: const TextStyle(
                color: AscendiaTheme.primaryGreen,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
