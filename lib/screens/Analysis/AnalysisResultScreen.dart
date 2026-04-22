import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../Api/api_model/analysis_response.dart';
import '../../utils/app_colors.dart';
import '../Home/HomeScreen.dart';

class AnalysisResultScreen extends StatelessWidget {
  final AnalysisResponse result;
  final String inputType;
  final String inputValue;

  const AnalysisResultScreen({
    super.key,
    required this.result,
    required this.inputType,
    required this.inputValue,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          _buildSliverAppBar(),
          SliverToBoxAdapter(
            child: FadeInUp(
              duration: const Duration(milliseconds: 800),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Confidence Score Section
                    _buildConfidenceScoreSection(),
                    const SizedBox(height: 20),

                    // Percentage Cards
                    _buildPercentageCards(),
                    const SizedBox(height: 20),

                    // Summary Section
                    _buildInfoCard(
                      title: 'Summary',
                      icon: Icons.description,
                      content: result.summary,
                    ),
                    const SizedBox(height: 20),

                    // Explanation Section
                    _buildInfoCard(
                      title: 'Detailed Explanation',
                      icon: Icons.info_outline,
                      content: result.redFlags.isNotEmpty
                          ? 'The analysis identified several red flags that suggest this content may be misleading or false. However, there are also trustworthy signals that indicate some credibility. Please review the details below to understand the reasoning behind the verdict.'
                          : 'The analysis did not identify any significant red flags, and there are trustworthy signals that support the credibility of this content. Please review the details below for more information.',
                    ),
                    const SizedBox(height: 20),

                    // Recommendation Section
                    _buildInfoCard(
                      title: 'Recommendation',
                      icon: Icons.lightbulb_outline,
                      content: result.recommendation,
                      isHighlighted: true,
                    ),
                    const SizedBox(height: 20),

                    // Trustworthy Signals
                    if (result.trustworthySignals.isNotEmpty)
                      _buildListSection(
                        title: 'Trustworthy Signals',
                        icon: Icons.verified,
                        items: result.trustworthySignals,
                        color: Colors.green,
                      ),

                    // Red Flags
                    if (result.redFlags.isNotEmpty)
                      _buildListSection(
                        title: 'Red Flags',
                        icon: Icons.warning,
                        items: result.redFlags,
                        color: Colors.red,
                      ),

                    const SizedBox(height: 20),

                    // Action Buttons
                    _buildActionButtons(),
                    const SizedBox(height: 30),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSliverAppBar() {
    return SliverAppBar(
      expandedHeight: 200,
      pinned: true,
      backgroundColor: _getVerdictColor(),
      elevation: 0,
      leading: IconButton(
        icon: const Icon(Icons.arrow_back, color: Colors.white),
        onPressed: () {
          Get.offAll(() => HomeScreen());
        },
      ),
      flexibleSpace: FlexibleSpaceBar(
        background: Container(
          decoration: BoxDecoration(gradient: _getVerdictGradient()),
          child: Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ZoomIn(
                  child: Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(_getVerdictIcon(), size: 60, color: Colors.white),
                  ),
                ),
                const SizedBox(height: 20),
                ElasticIn(
                  child: Text(
                    result.verdict.toUpperCase(),
                    style: const TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                      letterSpacing: 2,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                FadeInUp(
                  delay: const Duration(milliseconds: 200),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    decoration: BoxDecoration(
                      color: Colors.white.withOpacity(0.2),
                      borderRadius: BorderRadius.circular(25),
                    ),
                    child: Text(
                      _getConfidenceText(),
                      style: const TextStyle(
                        fontSize: 14,
                        color: Colors.white,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildConfidenceScoreSection() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [_getConfidenceColor().withOpacity(0.1), Colors.white],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: _getConfidenceColor().withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Confidence Score',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: BoxDecoration(
                  color: _getConfidenceColor().withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(result.confidenceScore * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: _getConfidenceColor(),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: result.confidenceScore,
              backgroundColor: Colors.grey.shade200,
              color: _getConfidenceColor(),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _getConfidenceDescription(),
            style: const TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildPercentageCards() {
    return Row(
      children: [
        Expanded(child: _buildPercentageCard('FAKE', result.fakePercentage, Colors.red)),
        const SizedBox(width: 16),
        Expanded(child: _buildPercentageCard('REAL', result.realPercentage, Colors.green)),
      ],
    );
  }

  Widget _buildPercentageCard(String label, int percentage, Color color) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        children: [
          TweenAnimationBuilder(
            tween: IntTween(begin: 0, end: percentage),
            duration: const Duration(seconds: 1),
            builder: (context, int value, child) {
              return Text(
                '$value%',
                style: TextStyle(fontSize: 32, fontWeight: FontWeight.bold, color: color),
              );
            },
          ),
          const SizedBox(height: 8),
          Text(
            label,
            style: TextStyle(fontSize: 14, color: color, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required String content,
    bool isHighlighted = false,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
        border: isHighlighted
            ? Border.all(color: AppColors.primary.withOpacity(0.3), width: 2)
            : null,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: isHighlighted
                  ? AppColors.primary.withOpacity(0.05)
                  : AppColors.primary.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: AppColors.primary),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Text(
              content,
              style: TextStyle(
                fontSize: 14,
                color: isHighlighted ? AppColors.primary : AppColors.textDark,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildListSection({
    required String title,
    required IconData icon,
    required List<String> items,
    required Color color,
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.08),
            blurRadius: 15,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: color.withOpacity(0.05),
              borderRadius: const BorderRadius.only(
                topLeft: Radius.circular(20),
                topRight: Radius.circular(20),
              ),
            ),
            child: Row(
              children: [
                Icon(icon, size: 20, color: color),
                const SizedBox(width: 10),
                Text(
                  title,
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: color),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: items
                  .map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Container(
                            margin: const EdgeInsets.only(top: 4),
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              item,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textLight,
                                height: 1.4,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  )
                  .toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildActionButtons() {
    return Row(
      children: [
        Expanded(
          child: OutlinedButton.icon(
            onPressed: () {
              Get.offAll(() => HomeScreen());
            },
            icon: const Icon(Icons.home),
            label: const Text('Go Home'),
            style: OutlinedButton.styleFrom(
              foregroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
              side: BorderSide(color: AppColors.primary),
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: ElevatedButton.icon(
            onPressed: () {
              Get.back();
            },
            icon: const Icon(Icons.analytics_outlined),
            label: const Text('New Analysis'),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              padding: const EdgeInsets.symmetric(vertical: 14),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
            ),
          ),
        ),
      ],
    );
  }

  Color _getVerdictColor() {
    if (result.verdict.toUpperCase().contains('FAKE')) return Colors.red;
    if (result.verdict.toUpperCase().contains('REAL')) return Colors.green;
    return Colors.orange;
  }

  Gradient _getVerdictGradient() {
    if (result.verdict.toUpperCase().contains('FAKE')) {
      return const LinearGradient(colors: [Color(0xFFFF6B6B), Color(0xFFFF4757)]);
    } else if (result.verdict.toUpperCase().contains('REAL')) {
      return const LinearGradient(colors: [Color(0xFF51CF66), Color(0xFF40C057)]);
    } else {
      return const LinearGradient(colors: [Color(0xFFFFA94D), Color(0xFFFF922B)]);
    }
  }

  IconData _getVerdictIcon() {
    if (result.verdict.toUpperCase().contains('FAKE')) return Icons.error_outline;
    if (result.verdict.toUpperCase().contains('REAL')) return Icons.verified;
    return Icons.warning_amber;
  }

  String _getConfidenceText() {
    switch (result.confidence) {
      case 'HIGH':
        return 'High Confidence';
      case 'MEDIUM':
        return 'Medium Confidence';
      case 'LOW':
        return 'Low Confidence';
      default:
        return 'Unknown';
    }
  }

  Color _getConfidenceColor() {
    switch (result.confidence) {
      case 'HIGH':
        return Colors.green;
      case 'MEDIUM':
        return Colors.orange;
      case 'LOW':
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  String _getConfidenceDescription() {
    if (result.confidenceScore >= 0.8) {
      return 'Very high confidence in this analysis result.';
    } else if (result.confidenceScore >= 0.6) {
      return 'Good confidence level. Results are likely accurate.';
    } else if (result.confidenceScore >= 0.4) {
      return 'Moderate confidence. Consider verifying with additional sources.';
    } else {
      return 'Low confidence. We recommend analyzing this content again.';
    }
  }
}
