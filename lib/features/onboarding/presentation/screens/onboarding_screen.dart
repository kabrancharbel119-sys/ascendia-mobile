import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/theme/ascendia_theme.dart';

/// ÉCRAN ONBOARDING
/// Respect strict de la philosophie Ascendia :
/// - Pas de pression
/// - Pas de countdown
/// - Messages clairs et rassurants

class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final PageController _pageController = PageController();
  int _currentPage = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AscendiaTheme.backgroundLight,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView(
                controller: _pageController,
                onPageChanged: (index) {
                  setState(() => _currentPage = index);
                },
                children: const [
                  _OnboardingPage1(),
                  _OnboardingPage2(),
                  _OnboardingPage3(),
                ],
              ),
            ),
            
            // Indicateurs + bouton
            Padding(
              padding: const EdgeInsets.all(AscendiaTheme.spacingM),
              child: Column(
                children: [
                  // Indicateurs de page
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: List.generate(
                      3,
                      (index) => Container(
                        margin: const EdgeInsets.symmetric(horizontal: 4),
                        width: _currentPage == index ? 24 : 8,
                        height: 8,
                        decoration: BoxDecoration(
                          color: _currentPage == index
                              ? AscendiaTheme.primaryGreen
                              : AscendiaTheme.divider,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
                  
                  const SizedBox(height: AscendiaTheme.spacingM),
                  
                  // Bouton
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        if (_currentPage < 2) {
                          _pageController.nextPage(
                            duration: AscendiaAnimations.standard,
                            curve: Curves.easeInOut,
                          );
                        } else {
                          context.go('/signup');
                        }
                      },
                      child: Text(
                        _currentPage < 2 ? 'Continuer' : 'Créer mon compte',
                      ),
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
}

// ============================================
// PAGE 1 : LE PRINCIPE
// ============================================

class _OnboardingPage1 extends StatelessWidget {
  const _OnboardingPage1();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AscendiaTheme.spacingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Logo (placeholder)
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
              color: AscendiaTheme.primaryGreen,
              borderRadius: BorderRadius.circular(20),
            ),
            child: const Center(
              child: Text(
                'A',
                style: TextStyle(
                  fontSize: 48,
                  fontWeight: FontWeight.bold,
                  color: AscendiaTheme.accentGold,
                ),
              ),
            ),
          ),
          
          const SizedBox(height: AscendiaTheme.spacingXL),
          
          // Titre
          Text(
            'Achetez à votre rythme',
            style: Theme.of(context).textTheme.displayLarge,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: AscendiaTheme.spacingM),
          
          // Description
          Text(
            'Mettez de l\'argent de côté progressivement',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: AscendiaTheme.spacingS),
          
          // Message clé
          Container(
            padding: const EdgeInsets.all(AscendiaTheme.spacingS),
            decoration: BoxDecoration(
              color: AscendiaTheme.primaryGreen.withOpacity(0.05),
              borderRadius: AscendiaTheme.radiusStandard,
            ),
            child: Text(
              'Pas de crédit.\nPas de dette.',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AscendiaTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// PAGE 2 : LE CONTRÔLE
// ============================================

class _OnboardingPage2 extends StatelessWidget {
  const _OnboardingPage2();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AscendiaTheme.spacingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icône
          Icon(
            Icons.account_balance_wallet_outlined,
            size: 80,
            color: AscendiaTheme.accentGold,
          ),
          
          const SizedBox(height: AscendiaTheme.spacingXL),
          
          Text(
            'Votre argent reste le vôtre',
            style: Theme.of(context).textTheme.displayLarge,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: AscendiaTheme.spacingM),
          
          Text(
            'Vous pouvez récupérer votre argent à tout moment',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: AscendiaTheme.spacingS),
          
          Container(
            padding: const EdgeInsets.all(AscendiaTheme.spacingS),
            decoration: BoxDecoration(
              color: AscendiaTheme.accentGold.withOpacity(0.1),
              borderRadius: AscendiaTheme.radiusStandard,
            ),
            child: Text(
              'Décision finale = votre choix',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AscendiaTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}

// ============================================
// PAGE 3 : LES RÈGLES
// ============================================

class _OnboardingPage3 extends StatelessWidget {
  const _OnboardingPage3();

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AscendiaTheme.spacingL),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          // Icône
          Icon(
            Icons.check_circle_outline,
            size: 80,
            color: AscendiaTheme.successGreen,
          ),
          
          const SizedBox(height: AscendiaTheme.spacingXL),
          
          Text(
            'Un cadre clair',
            style: Theme.of(context).textTheme.displayLarge,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: AscendiaTheme.spacingM),
          
          Text(
            'Des délais raisonnables selon votre objectif',
            style: Theme.of(context).textTheme.bodyLarge,
            textAlign: TextAlign.center,
          ),
          
          const SizedBox(height: AscendiaTheme.spacingS),
          
          Container(
            padding: const EdgeInsets.all(AscendiaTheme.spacingS),
            decoration: BoxDecoration(
              color: AscendiaTheme.successGreen.withOpacity(0.1),
              borderRadius: AscendiaTheme.radiusStandard,
            ),
            child: Text(
              'Rien n\'est irréversible sans votre accord',
              style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                    color: AscendiaTheme.primaryGreen,
                    fontWeight: FontWeight.w600,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
