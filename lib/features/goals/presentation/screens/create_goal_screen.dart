import 'package:flutter/material.dart';
import '../../../../core/theme/ascendia_theme.dart';
import '../../../../core/services/products_service.dart';
import '../../../../core/services/goals_service.dart';
import '../../../../core/services/storage_service.dart';

class CreateGoalScreen extends StatefulWidget {
  const CreateGoalScreen({super.key});

  @override
  State<CreateGoalScreen> createState() => _CreateGoalScreenState();
}

class _CreateGoalScreenState extends State<CreateGoalScreen> {
  String? _userId;
  
  bool _isLoadingProducts = true;
  bool _isCreating = false;
  
  List<Map<String, dynamic>> _products = [];
  Map<String, dynamic>? _selectedProduct;
  Map<String, dynamic>? _selectedModel;
  
  int _commitmentPct = 50;

  @override
  void initState() {
    super.initState();
    _loadUserId();
    _loadProducts();
  }

  Future<void> _loadUserId() async {
    final userId = await StorageService().getUserId();
    setState(() {
      _userId = userId;
    });
  }

  Future<void> _loadProducts() async {
    try {
      final products = await ProductsService().getAllProducts();
      setState(() {
        _products = products;
        _isLoadingProducts = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingProducts = false;
      });
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur: $e'),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<void> _createGoal() async {
    if (_userId == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Utilisateur non connecté'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    if (_selectedModel == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Veuillez sélectionner un produit'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    setState(() {
      _isCreating = true;
    });

    try {
      // Récupérer le merchant_id du produit sélectionné
final merchantId = _selectedProduct!['merchant_id'];
      
      
      final targetAmount = int.parse(_selectedModel!['price_xof'].toString().split('.')[0]);

      await GoalsService().createGoal(
        productModelId: _selectedModel!['id'],
        merchantId: merchantId,
        targetAmountXof: targetAmount,
        commitmentThresholdPct: _commitmentPct,
      );

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Objectif créé avec succès !'),
            backgroundColor: Colors.green,
          ),
        );

        // Attendre 2 secondes puis retourner au dashboard
        await Future.delayed(const Duration(seconds: 2));
        if (mounted) {
          Navigator.pop(context);
        }
      }
    } catch (e) {
      print('Erreur création goal: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la création de l\'objectif'),
            backgroundColor: Colors.red,
          ),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          _isCreating = false;
        });
      }
    }
  }

  String _formatAmount(String amount) {
    final value = int.parse(amount.split('.')[0]);
    return value.toString().replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]} ',
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AscendiaTheme.background,
      appBar: AppBar(
        backgroundColor: AscendiaTheme.primaryGreen,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Créer un Objectif',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
      body: _isLoadingProducts
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Choisissez votre produit',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AscendiaTheme.textDark,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Liste des produits
                  ..._products.map((product) {
                    final isExpanded = _selectedProduct?['id'] == product['id'];
                    
                    return Column(
                      children: [
                        InkWell(
                          onTap: () {
                            setState(() {
                              if (isExpanded) {
                                _selectedProduct = null;
                              } else {
                                _selectedProduct = product;
                                _selectedModel = null;
                              }
                            });
                          },
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                              border: Border.all(
                                color: isExpanded 
                                    ? AscendiaTheme.primaryGreen 
                                    : Colors.grey[300]!,
                                width: isExpanded ? 2 : 1,
                              ),
                            ),
                            child: Row(
                              children: [
                                Icon(
                                  _getProductIcon(product['name']),
                                  color: AscendiaTheme.primaryGreen,
                                  size: 32,
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Text(
                                    product['name'],
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                ),
                                Icon(
                                  isExpanded 
                                      ? Icons.keyboard_arrow_up 
                                      : Icons.keyboard_arrow_down,
                                  color: Colors.grey,
                                ),
                              ],
                            ),
                          ),
                        ),
                        
                        // Modèles du produit
                        if (isExpanded && product['models'] != null)
                          ...List<Map<String, dynamic>>.from(product['models'])
                              .map((model) {
                            final isSelected = _selectedModel?['id'] == model['id'];
                            
                            return Padding(
                              padding: const EdgeInsets.only(top: 8, left: 16),
                              child: InkWell(
                                onTap: () {
                                  setState(() {
                                    _selectedModel = model;
                                  });
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(16),
                                  decoration: BoxDecoration(
                                    color: isSelected 
                                        ? AscendiaTheme.primaryGreen.withOpacity(0.1)
                                        : Colors.white,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isSelected 
                                          ? AscendiaTheme.primaryGreen 
                                          : Colors.grey[300]!,
                                      width: isSelected ? 2 : 1,
                                    ),
                                  ),
                                  child: Row(
                                    children: [
                                      if (isSelected)
                                        const Icon(
                                          Icons.check_circle,
                                          color: AscendiaTheme.primaryGreen,
                                          size: 24,
                                        ),
                                      if (isSelected) const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              model['model_name'],
                                              style: const TextStyle(
                                                fontSize: 15,
                                                fontWeight: FontWeight.w600,
                                              ),
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              '${_formatAmount(model['price_xof'].toString())} FCFA',
                                              style: const TextStyle(
                                                color: AscendiaTheme.accentGold,
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            if (model['stock_quantity'] != null)
                                              Text(
                                                'Stock: ${model['stock_quantity']}',
                                                style: TextStyle(
                                                  color: Colors.grey[600],
                                                  fontSize: 12,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            );
                          }).toList(),
                        
                        const SizedBox(height: 12),
                      ],
                    );
                  }).toList(),

                  if (_selectedModel != null) ...[
                    const SizedBox(height: 24),
                    const Divider(),
                    const SizedBox(height: 24),

                    // Engagement
                    const Text(
                      'Niveau d\'engagement',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AscendiaTheme.textDark,
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Fonds bloqués : $_commitmentPct%',
                      style: TextStyle(
                        color: Colors.grey[700],
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 16),
                    
                    Slider(
                      value: _commitmentPct.toDouble(),
                      min: 0,
                      max: 100,
                      divisions: 10,
                      activeColor: AscendiaTheme.primaryGreen,
                      label: '$_commitmentPct%',
                      onChanged: (value) {
                        setState(() {
                          _commitmentPct = value.toInt();
                        });
                      },
                    ),

                    const SizedBox(height: 32),

                    // Bouton créer
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isCreating ? null : _createGoal,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AscendiaTheme.primaryGreen,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: _isCreating
                            ? const SizedBox(
                                height: 20,
                                width: 20,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text(
                                'Créer mon objectif',
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
    );
  }

  IconData _getProductIcon(String productName) {
    if (productName.toLowerCase().contains('réfrigérateur')) {
      return Icons.kitchen;
    } else if (productName.toLowerCase().contains('cuisinière')) {
      return Icons.fire_extinguisher;
    } else if (productName.toLowerCase().contains('micro-ondes')) {
      return Icons.microwave;
    }
    return Icons.shopping_bag;
  }
}