import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../../../core/services/api_service.dart';
import '../../../../core/services/storage_service.dart';

class HistoryScreen extends StatefulWidget {
  const HistoryScreen({Key? key}) : super(key: key);

  @override
  State<HistoryScreen> createState() => _HistoryScreenState();
}

class _HistoryScreenState extends State<HistoryScreen> {
  final ApiService _apiService = ApiService();
  bool _isLoading = true;
  List<dynamic> _payments = [];
  int _total = 0;

  @override
  void initState() {
    super.initState();
    _loadHistory();
  }

  Future<void> _loadHistory() async {
    setState(() => _isLoading = true);

    try {
      final response = await _apiService.get('/payments/history?limit=50');
      
      setState(() {
        _payments = response.data['payments'];
        _total = response.data['total'];
        _isLoading = false;
      });
    } catch (e) {
      print('Error loading history: $e');
      setState(() => _isLoading = false);
    }
  }

  String _formatDate(String dateStr) {
    final date = DateTime.parse(dateStr);
    final now = DateTime.now();
    final diff = now.difference(date);

    if (diff.inDays == 0) {
      return "Aujourd'hui ${DateFormat('HH:mm').format(date)}";
    } else if (diff.inDays == 1) {
      return "Hier ${DateFormat('HH:mm').format(date)}";
    } else {
      return DateFormat('dd/MM/yyyy HH:mm').format(date);
    }
  }

  String _formatAmount(dynamic amount) {
    final num = double.parse(amount.toString());
    final formatter = NumberFormat('#,###', 'fr_FR');
    return '${formatter.format(num)} FCFA';
  }

  IconData _getIcon(String direction) {
    return direction == 'inbound' ? Icons.arrow_downward : Icons.arrow_upward;
  }

  Color _getColor(String direction) {
    return direction == 'inbound' ? Colors.green : Colors.red;
  }

  String _getLabel(String direction) {
    return direction == 'inbound' ? 'Dépôt' : 'Retrait';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Historique'),
        backgroundColor: const Color(0xFF6C63FF),
        foregroundColor: Colors.white,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _payments.isEmpty
              ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.receipt_long,
                        size: 80,
                        color: Colors.grey[400],
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'Aucune transaction',
                        style: TextStyle(
                          fontSize: 18,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadHistory,
                  child: ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _payments.length,
                    itemBuilder: (context, index) {
                      final payment = _payments[index];
                      final direction = payment['direction'];
                      
                      return Card(
                        margin: const EdgeInsets.only(bottom: 12),
                        child: ListTile(
                          leading: CircleAvatar(
                            backgroundColor: _getColor(direction).withOpacity(0.1),
                            child: Icon(
                              _getIcon(direction),
                              color: _getColor(direction),
                            ),
                          ),
                          title: Text(
                            _getLabel(direction),
                            style: const TextStyle(
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          subtitle: Text(
                            _formatDate(payment['created_at']),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 12,
                            ),
                          ),
                          trailing: Text(
                            _formatAmount(payment['amount_xof']),
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: _getColor(direction),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
                ),
    );
  }
}