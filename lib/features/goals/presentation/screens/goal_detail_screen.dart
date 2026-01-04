import 'package:flutter/material.dart';
import '../../../../core/theme/ascendia_theme.dart';

class GoalDetailScreen extends StatelessWidget {
  final String goalId;
  
  const GoalDetailScreen({
    super.key,
    required this.goalId,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AscendiaTheme.backgroundLight,
      appBar: AppBar(
        title: const Text('Mon objectif'),
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(AscendiaTheme.spacingM),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                'Détails de l\'objectif',
                style: Theme.of(context).textTheme.displayMedium,
              ),
              const SizedBox(height: AscendiaTheme.spacingM),
              Text('Goal ID: $goalId'),
            ],
          ),
        ),
      ),
    );
  }
}