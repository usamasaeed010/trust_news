import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:trust_news/screens/Analysis/AnalysisScreen.dart';
import 'package:trust_news/screens/History/HistoryScreen.dart';

import '../../controllers/AuthController.dart';
import '../../utils/app_colors.dart';

class HomeScreenWidget extends StatefulWidget {
  final VoidCallback? onOpenHistory;

  const HomeScreenWidget({super.key, this.onOpenHistory});

  @override
  State<HomeScreenWidget> createState() => _HomeScreenWidgetState();
}

class _HomeScreenWidgetState extends State<HomeScreenWidget>
    with TickerProviderStateMixin {
  final AuthController authController = Get.find<AuthController>();

  late AnimationController _fadeController;
  late Animation<double> _fadeAnimation;
  late AnimationController _scaleController;
  late Animation<double> _scaleAnimation;

  // Animation controllers for vertical cards
  late AnimationController _analyzeCardController;
  late Animation<double> _analyzeCardAnimation;
  late AnimationController _historyCardController;
  late Animation<double> _historyCardAnimation;

  @override
  void initState() {
    super.initState();
    _loadUserData();
    _initAnimations();
  }

  void _initAnimations() {
    _fadeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    );
    _fadeAnimation = Tween<double>(
      begin: 0.0,
      end: 1.0,
    ).animate(CurvedAnimation(parent: _fadeController, curve: Curves.easeIn));

    _scaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _scaleAnimation = Tween<double>(begin: 0.9, end: 1.0).animate(
      CurvedAnimation(parent: _scaleController, curve: Curves.easeOutBack),
    );

    // Animation for Analyze News card
    _analyzeCardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _analyzeCardAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _analyzeCardController,
        curve: Curves.easeOutCubic,
      ),
    );

    // Animation for History card
    _historyCardController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _historyCardAnimation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(
        parent: _historyCardController,
        curve: Curves.easeOutCubic,
      ),
    );

    _fadeController.forward();
    _scaleController.forward();
    _analyzeCardController.forward();
    _historyCardController.forward();
  }

  Future<void> _loadUserData() async {
    await authController.loadUserProfile();
  }

  @override
  void dispose() {
    _fadeController.dispose();
    _scaleController.dispose();
    _analyzeCardController.dispose();
    _historyCardController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Obx(() {
        if (authController.isLoading.value) {
          return const Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(
                  'Loading your dashboard...',
                  style: TextStyle(color: AppColors.textLight),
                ),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () async {
            await authController.loadUserProfile();
            await Future.delayed(const Duration(milliseconds: 500));
          },
          color: AppColors.primary,
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(20, 24, 20, 20),
            child: FadeTransition(
              opacity: _fadeAnimation,
              child: ScaleTransition(
                scale: _scaleAnimation,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _buildWelcomeCard(),
                    const SizedBox(height: 24),
                    _buildVerticalActionCards(),
                    const SizedBox(height: 20),
                    _buildMotivationalQuote(),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        );
      }),
    );
  }

  Widget _buildWelcomeCard() {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 800),
      builder: (context, double value, child) {
        return Transform.scale(
          scale: value,
          child: Opacity(opacity: value, child: child),
        );
      },
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(20), // Reduced from 24
        decoration: BoxDecoration(
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [AppColors.primary, AppColors.secondary],
          ),
          borderRadius: BorderRadius.circular(24),
          boxShadow: [
            BoxShadow(
              color: AppColors.primary.withOpacity(0.3),
              blurRadius: 20,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min, // Add this
          children: [
            Row(
              children: [
                Hero(
                  tag: 'userAvatar',
                  child: Container(
                    padding: const EdgeInsets.all(10), // Reduced from 12
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.person_outline,
                      color: Colors.white,
                      size: 24,
                    ), // Reduced from 28
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Text(
                        'Welcome back,',
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: 13, // Reduced from 14
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 2), // Reduced from 4
                      Text(
                        authController.userName.value,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 20, // Reduced from 22
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16), // Reduced from 20
            TweenAnimationBuilder(
              tween: Tween<double>(begin: 0, end: 1),
              duration: const Duration(milliseconds: 500),
              builder: (context, double value, child) {
                return Transform.translate(
                  offset: Offset(0, 20 * (1 - value)),
                  child: Opacity(opacity: value, child: child),
                );
              },
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 10,
                ), // Reduced padding
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.15),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: Colors.white.withOpacity(0.3)),
                ),
                child: const Row(
                  children: [
                    Icon(
                      Icons.verified_outlined,
                      color: Colors.white,
                      size: 18,
                    ), // Reduced from 20
                    SizedBox(width: 10), // Reduced from 12
                    Expanded(
                      child: Text(
                        'Fight misinformation with AI-powered verification',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12, // Reduced from 13
                          fontWeight: FontWeight.w500,
                        ),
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

  Widget _buildVerticalActionCards() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        // Analyze News Card - Vertical
        AnimatedBuilder(
          animation: _analyzeCardAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, 50 * (1 - _analyzeCardAnimation.value)),
              child: Opacity(
                opacity: _analyzeCardAnimation.value,
                child: child,
              ),
            );
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                _navigateToAnalysis();
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 16), // Reduced from 20
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.primary.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Background gradient
                    Container(
                      height: 120, // Reduced from 140
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.primary,
                            AppColors.primary.withOpacity(0.8),
                            AppColors.secondary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    // Content
                    Container(
                      height: 120, // Reduced from 140
                      padding: const EdgeInsets.all(16), // Reduced from 20
                      child: Row(
                        children: [
                          // Icon Section
                          Container(
                            padding: const EdgeInsets.all(
                              12,
                            ), // Reduced from 16
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(
                                14,
                              ), // Reduced from 16
                            ),
                            child: const Icon(
                              Icons.search_outlined,
                              color: Colors.white,
                              size: 32,
                            ), // Reduced from 40
                          ),
                          const SizedBox(width: 16), // Reduced from 20
                          // Text Section
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'Analyze News',
                                  style: TextStyle(
                                    fontSize: 18, // Reduced from 22
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4), // Reduced from 8
                                Text(
                                  'Check credibility of news articles',
                                  style: TextStyle(
                                    fontSize: 11, // Reduced from 13
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                                const SizedBox(height: 8), // Reduced from 12
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ), // Reduced padding
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(
                                      16,
                                    ), // Reduced from 20
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'Start',
                                        style: TextStyle(
                                          fontSize: 11, // Reduced from 12
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward,
                                        size: 12,
                                        color: Colors.white,
                                      ), // Reduced from 14
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Arrow indicator
                          Container(
                            padding: const EdgeInsets.all(6), // Reduced from 8
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right,
                              color: Colors.white,
                              size: 20,
                            ), // Reduced from 24
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),

        // History Card - Vertical
        AnimatedBuilder(
          animation: _historyCardAnimation,
          builder: (context, child) {
            return Transform.translate(
              offset: Offset(0, 50 * (1 - _historyCardAnimation.value)),
              child: Opacity(
                opacity: _historyCardAnimation.value,
                child: child,
              ),
            );
          },
          child: MouseRegion(
            cursor: SystemMouseCursors.click,
            child: GestureDetector(
              onTap: () {
                _navigateToHistory();
              },
              child: Container(
                margin: const EdgeInsets.only(bottom: 0),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: AppColors.secondary.withOpacity(0.2),
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Stack(
                  children: [
                    // Background gradient
                    Container(
                      height: 120, // Reduced from 140
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            AppColors.secondary,
                            AppColors.secondary.withOpacity(0.8),
                            AppColors.primary,
                          ],
                        ),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                    // Content
                    Container(
                      height: 120, // Reduced from 140
                      padding: const EdgeInsets.all(16), // Reduced from 20
                      child: Row(
                        children: [
                          // Icon Section
                          Container(
                            padding: const EdgeInsets.all(
                              12,
                            ), // Reduced from 16
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              borderRadius: BorderRadius.circular(
                                14,
                              ), // Reduced from 16
                            ),
                            child: const Icon(
                              Icons.history_outlined,
                              color: Colors.white,
                              size: 32, // Reduced from 40
                            ),
                          ),
                          const SizedBox(width: 16), // Reduced from 20
                          // Text Section
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                const Text(
                                  'History',
                                  style: TextStyle(
                                    fontSize: 18, // Reduced from 22
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 4), // Reduced from 8
                                Text(
                                  'View your past analysis results',
                                  style: TextStyle(
                                    fontSize: 11, // Reduced from 13
                                    color: Colors.white.withOpacity(0.9),
                                  ),
                                ),
                                const SizedBox(height: 8), // Reduced from 12
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ), // Reduced padding
                                  decoration: BoxDecoration(
                                    color: Colors.white.withOpacity(0.2),
                                    borderRadius: BorderRadius.circular(
                                      16,
                                    ), // Reduced from 20
                                  ),
                                  child: const Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Text(
                                        'View',
                                        style: TextStyle(
                                          fontSize: 11, // Reduced from 12
                                          color: Colors.white,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      SizedBox(width: 4),
                                      Icon(
                                        Icons.arrow_forward,
                                        size: 12,
                                        color: Colors.white,
                                      ), // Reduced from 14
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                          // Arrow indicator
                          Container(
                            padding: const EdgeInsets.all(6), // Reduced from 8
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(
                              Icons.chevron_right,
                              color: Colors.white,
                              size: 20,
                            ), // Reduced from 24
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildMotivationalQuote() {
    return TweenAnimationBuilder(
      tween: Tween<double>(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      builder: (context, double value, child) {
        return Opacity(
          opacity: value,
          child: Transform.translate(
            offset: Offset(0, 20 * (1 - value)),
            child: child,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(16), // Reduced from 20
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: Colors.grey.shade100),
          boxShadow: [
            BoxShadow(
              color: Colors.grey.withOpacity(0.05),
              blurRadius: 10,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(8), // Reduced from 10
              decoration: BoxDecoration(
                color: AppColors.primary.withOpacity(0.1),
                borderRadius: BorderRadius.circular(10), // Reduced from 12
              ),
              child: const Icon(
                Icons.emoji_objects_outlined,
                color: AppColors.primary,
                size: 20,
              ), // Reduced from 24
            ),
            const SizedBox(width: 12), // Reduced from 16
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    'Daily Tip',
                    style: TextStyle(
                      fontSize: 11, // Reduced from 12
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                  const SizedBox(height: 2), // Reduced from 4
                  Text(
                    'Always verify news from multiple reliable sources before sharing.',
                    style: TextStyle(
                      fontSize: 12, // Reduced from 13
                      color: AppColors.textLight,
                      height: 1.3, // Reduced from 1.4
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

  void _navigateToAnalysis() async {
    await Future.delayed(const Duration(milliseconds: 100));
    Get.to(() => const AnalysisScreen(), transition: Transition.rightToLeft);
  }

  void _navigateToHistory() async {
    await Future.delayed(const Duration(milliseconds: 100));
    if (widget.onOpenHistory != null) {
      widget.onOpenHistory!();
      return;
    }
    Get.to(() => HistoryScreen(), transition: Transition.rightToLeft);
  }
}
