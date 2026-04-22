import 'package:animate_do/animate_do.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../../controllers/NewsAnalysisController.dart';
import '../../utils/app_colors.dart';
import '../Home/HomeScreen.dart';

class HistoryDetailScreen extends StatelessWidget {
  final Map<String, dynamic> historyItem;
  final NewsAnalysisController controller = Get.find<NewsAnalysisController>();

  HistoryDetailScreen({super.key, required this.historyItem});

  @override
  Widget build(BuildContext context) {
    final timestamp = DateTime.parse(historyItem['timestamp']);
    final verdict = historyItem['verdict'];
    final inputType = historyItem['inputType'];
    final inputValue = historyItem['inputValue'];
    final confidence = historyItem['confidence'];
    final confidenceScore = historyItem['confidenceScore'] ?? 0.0;
    final fakePercentage = historyItem['fakePercentage'] ?? 0;
    final realPercentage = historyItem['realPercentage'] ?? 100 - fakePercentage;
    final summary = historyItem['summary'] ?? 'No summary available';
    final recommendation = historyItem['recommendation'] ?? 'No recommendation available';
    final newsType = historyItem['newsType'] ?? 'General';
    final redFlags = List<String>.from(historyItem['redFlags'] ?? []);
    final trustworthySignals = List<String>.from(historyItem['trustworthySignals'] ?? []);

    return Scaffold(
      backgroundColor: AppColors.background,
      body: CustomScrollView(
        slivers: [
          // Animated App Bar
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: AppColors.primary,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back, color: Colors.white),
              onPressed: () => Get.back(),
            ),
            flexibleSpace: FlexibleSpaceBar(
              background: FadeInDown(
                child: Container(
                  decoration: BoxDecoration(gradient: controller.getVerdictGradient(verdict)),
                  child: SafeArea(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Spacer(),
                        ZoomIn(
                          child: Container(
                            padding: const EdgeInsets.all(20),
                            decoration: BoxDecoration(
                              color: Colors.white.withOpacity(0.2),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              controller.getVerdictIcon(verdict),
                              size: 60,
                              color: Colors.white,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),
                        ElasticIn(
                          child: Text(
                            verdict.toUpperCase(),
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
                              controller.getConfidenceText(confidence),
                              style: const TextStyle(
                                fontSize: 14,
                                color: Colors.white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),

          // Content
          SliverToBoxAdapter(
            child: FadeInUp(
              duration: const Duration(milliseconds: 800),
              delay: const Duration(milliseconds: 300),
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Confidence Score Section
                    _buildConfidenceScoreSection(confidenceScore, confidence),

                    const SizedBox(height: 20),

                    // Percentage Cards
                    _buildPercentageCards(fakePercentage, realPercentage),

                    const SizedBox(height: 20),

                    // Main Info Cards
                    _buildInfoCard(
                      title: 'Analysis Details',
                      icon: Icons.analytics_outlined,
                      children: [
                        _buildInfoRow(
                          icon: Icons.category,
                          label: 'Input Type',
                          value: inputType.toUpperCase(),
                        ),
                        const Divider(height: 24),
                        _buildInfoRow(icon: Icons.label, label: 'News Type', value: newsType),
                        const Divider(height: 24),
                        _buildInfoRow(
                          icon: Icons.access_time,
                          label: 'Date & Time',
                          value: _formatFullDateTime(timestamp),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Content Card
                    _buildInfoCard(
                      title: 'Analyzed Content',
                      icon: Icons.content_copy,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            color: AppColors.background,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: Colors.grey.shade200),
                          ),
                          child: Text(
                            inputValue,
                            style: const TextStyle(
                              fontSize: 14,
                              color: AppColors.textDark,
                              height: 1.5,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Summary Card
                    _buildInfoCard(
                      title: 'Summary',
                      icon: Icons.description,
                      children: [
                        Text(
                          summary,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textDark,
                            height: 1.5,
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Recommendation Card
                    _buildInfoCard(
                      title: 'Recommendation',
                      icon: Icons.lightbulb_outline,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(16),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                controller.getConfidenceColor(confidence).withOpacity(0.1),
                                controller.getConfidenceColor(confidence).withOpacity(0.05),
                              ],
                            ),
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(
                              color: controller.getConfidenceColor(confidence).withOpacity(0.3),
                            ),
                          ),
                          child: Text(
                            recommendation,
                            style: TextStyle(
                              fontSize: 14,
                              color: controller.getConfidenceColor(confidence),
                              height: 1.5,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 20),

                    // Trustworthy Signals
                    if (trustworthySignals.isNotEmpty)
                      _buildListSection(
                        title: 'Trustworthy Signals',
                        icon: Icons.verified,
                        items: trustworthySignals,
                        color: Colors.green,
                      ),

                    // Red Flags
                    if (redFlags.isNotEmpty)
                      _buildListSection(
                        title: 'Red Flags',
                        icon: Icons.warning,
                        items: redFlags,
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

  Widget _buildConfidenceScoreSection(double confidenceScore, String confidence) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [controller.getConfidenceColor(confidence).withOpacity(0.1), Colors.white],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: controller.getConfidenceColor(confidence).withOpacity(0.3)),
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
                  color: controller.getConfidenceColor(confidence).withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${(confidenceScore * 100).toInt()}%',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: controller.getConfidenceColor(confidence),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: LinearProgressIndicator(
              value: confidenceScore,
              backgroundColor: Colors.grey.shade200,
              color: controller.getConfidenceColor(confidence),
              minHeight: 10,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            _getConfidenceDescription(confidenceScore),
            style: const TextStyle(fontSize: 12, color: AppColors.textLight),
          ),
        ],
      ),
    );
  }

  Widget _buildPercentageCards(int fakePercentage, int realPercentage) {
    return Row(
      children: [
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.red.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.red.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                TweenAnimationBuilder(
                  tween: IntTween(begin: 0, end: fakePercentage),
                  duration: const Duration(seconds: 1),
                  builder: (context, int value, child) {
                    return Text(
                      '$value%',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.red,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'FAKE',
                  style: TextStyle(fontSize: 14, color: Colors.red, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              color: Colors.green.withOpacity(0.1),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: Colors.green.withOpacity(0.3)),
            ),
            child: Column(
              children: [
                TweenAnimationBuilder(
                  tween: IntTween(begin: 0, end: realPercentage),
                  duration: const Duration(seconds: 1),
                  builder: (context, int value, child) {
                    return Text(
                      '$value%',
                      style: const TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.green,
                      ),
                    );
                  },
                ),
                const SizedBox(height: 8),
                const Text(
                  'REAL',
                  style: TextStyle(fontSize: 14, color: Colors.green, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildInfoCard({
    required String title,
    required IconData icon,
    required List<Widget> children,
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
              color: AppColors.primary.withOpacity(0.05),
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
            child: Column(children: children),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow({required IconData icon, required String label, required String value}) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withOpacity(0.1),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: AppColors.primary),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textLight,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textDark,
                ),
              ),
            ],
          ),
        ),
      ],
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
            onPressed: () => Get.back(),
            icon: const Icon(Icons.arrow_back),
            label: const Text('Back'),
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
              Get.offAll(() => HomeScreen());
            },
            icon: const Icon(Icons.home),
            label: const Text('Go Home'),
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

  String _getConfidenceDescription(double score) {
    if (score >= 0.8) {
      return 'Very high confidence in this analysis result.';
    } else if (score >= 0.6) {
      return 'Good confidence level. Results are likely accurate.';
    } else if (score >= 0.4) {
      return 'Moderate confidence. Consider verifying with additional sources.';
    } else {
      return 'Low confidence. We recommend analyzing this content again.';
    }
  }

  String _formatFullDateTime(DateTime dateTime) {
    const weekdays = ['Monday', 'Tuesday', 'Wednesday', 'Thursday', 'Friday', 'Saturday', 'Sunday'];
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];

    String weekday = weekdays[dateTime.weekday - 1];
    String month = months[dateTime.month - 1];
    String day = '${dateTime.day}';
    String year = '${dateTime.year}';
    String time = _formatTime(dateTime);

    return '$weekday, $month $day, $year • $time';
  }

  String _formatTime(DateTime time) {
    int hour = time.hour;
    int minute = time.minute;
    String period = hour >= 12 ? 'PM' : 'AM';
    int displayHour = hour > 12 ? hour - 12 : (hour == 0 ? 12 : hour);
    String minuteStr = minute.toString().padLeft(2, '0');
    return '$displayHour:$minuteStr $period';
  }
}
