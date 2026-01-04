import 'package:flutter/material.dart';
import '../../../../core/theme/ascendia_theme.dart';
import '../../../../core/services/api_service.dart';

class AdminMetricsScreen extends StatefulWidget {
  const AdminMetricsScreen({Key? key}) : super(key: key);

  @override
  State<AdminMetricsScreen> createState() => _AdminMetricsScreenState();
}

class _AdminMetricsScreenState extends State<AdminMetricsScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  Map<String, dynamic>? _metrics;
  String? _error;

  @override
  void initState() {
    super.initState();
    _loadMetrics();
  }

  Future<void> _loadMetrics() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final response = await _apiService.get('/admin/metrics');
      
      setState(() {
        _metrics = response.data['metrics'];
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = e.toString();
        _isLoading = false;
      });
    }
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
          'Métriques Admin',
          style: TextStyle(
            color: Colors.white,
            fontSize: 20,
            fontWeight: FontWeight.w600,
          ),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh, color: Colors.white),
            onPressed: _loadMetrics,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.error_outline, size: 64, color: Colors.red),
                      const SizedBox(height: 16),
                      Text('Erreur: $_error'),
                      const SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: _loadMetrics,
                        child: const Text('Réessayer'),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadMetrics,
                  child: SingleChildScrollView(
                    physics: const AlwaysScrollableScrollPhysics(),
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        // Titre
                        const Text(
                          'Tableau de bord bêta',
                          style: TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: AscendiaTheme.textDark,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Données en temps réel',
                          style: TextStyle(
                            fontSize: 14,
                            color: Colors.grey[600],
                          ),
                        ),
                        const SizedBox(height: 32),

                        // Section Utilisateurs
                        _buildSectionTitle('👥 Utilisateurs'),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Total',
                                value: '${_metrics!['users']['total']}',
                                color: Colors.blue,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Dépôts/user',
                                value: '${_metrics!['users']['avgDepositsPerUser']}',
                                color: Colors.green,
                                subtitle: 'moyenne',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Section Dépôts
                        _buildSectionTitle('💰 Dépôts'),
                        const SizedBox(height: 16),
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Total',
                                value: '${_metrics!['deposits']['total']}',
                                color: Colors.orange,
                              ),
                            ),
                            const SizedBox(width: 16),
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Délai moyen',
                                value: '${_metrics!['deposits']['avgDelayBetweenDeposits']}j',
                                color: Colors.purple,
                                subtitle: 'entre 2 dépôts',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Section Objectifs
                        _buildSectionTitle('🎯 Objectifs'),
                        const SizedBox(height: 16),
                        
                        // Total objectifs
                        _buildMetricCard(
                          title: 'Total créés',
                          value: '${_metrics!['goals']['total']}',
                          color: AscendiaTheme.primaryGreen,
                          fullWidth: true,
                        ),
                        
                        const SizedBox(height: 16),
                        
                        // Statuts
                        Row(
                          children: [
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Complétés',
                                value: '${_metrics!['goals']['completed']}',
                                color: Colors.green,
                                subtitle: '${_metrics!['goals']['completionRate']}%',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Actifs',
                                value: '${_metrics!['goals']['active']}',
                                color: Colors.blue,
                                subtitle: '${_metrics!['goals']['activeRate']}%',
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: _buildMetricCard(
                                title: 'Abandonnés',
                                value: '${_metrics!['goals']['abandoned']}',
                                color: Colors.red,
                                subtitle: '${_metrics!['goals']['abandonmentRate']}%',
                              ),
                            ),
                          ],
                        ),

                        const SizedBox(height: 32),

                        // Graphique de répartition
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey[200]!),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text(
                                'Répartition des objectifs',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const SizedBox(height: 20),
                              _buildProgressBar(
                                'Complétés',
                                _metrics!['goals']['completionRate'],
                                Colors.green,
                              ),
                              const SizedBox(height: 12),
                              _buildProgressBar(
                                'Actifs',
                                _metrics!['goals']['activeRate'],
                                Colors.blue,
                              ),
                              const SizedBox(height: 12),
                              _buildProgressBar(
                                'Abandonnés',
                                _metrics!['goals']['abandonmentRate'],
                                Colors.red,
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(height: 32),
                      ],
                    ),
                  ),
                ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        color: AscendiaTheme.textDark,
      ),
    );
  }

  Widget _buildMetricCard({
    required String title,
    required String value,
    required Color color,
    String? subtitle,
    bool fullWidth = false,
  }) {
    return Container(
      width: fullWidth ? double.infinity : null,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color.withOpacity(0.3), width: 2),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              fontSize: 12,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          if (subtitle != null) ...[
            const SizedBox(height: 4),
            Text(
              subtitle,
              style: TextStyle(
                fontSize: 11,
                color: Colors.grey[500],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProgressBar(String label, double percentage, Color color) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            Text(
              '${percentage.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ClipRRect(
          borderRadius: BorderRadius.circular(8),
          child: LinearProgressIndicator(
            value: percentage / 100,
            backgroundColor: Colors.grey[200],
            valueColor: AlwaysStoppedAnimation<Color>(color),
            minHeight: 10,
          ),
        ),
      ],
    );
  }
}
