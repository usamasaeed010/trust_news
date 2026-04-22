import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';

part 'analysis_response.g.dart';

@JsonSerializable()
class AnalysisResponse {
  @JsonKey(name: 'success')
  final bool success;

  @JsonKey(name: 'is_fake')
  final bool isFake;

  @JsonKey(name: 'fake_percentage')
  final int fakePercentage;

  @JsonKey(name: 'confidence')
  final String confidence;

  @JsonKey(name: 'verdict')
  final String verdict;

  @JsonKey(name: 'summary')
  final String summary;

  @JsonKey(name: 'recommendation')
  final String recommendation;

  @JsonKey(name: 'news_type')
  final String newsType;

  @JsonKey(name: 'red_flags')
  final List<String> redFlags;

  @JsonKey(name: 'trustworthy_signals')
  final List<String> trustworthySignals;

  AnalysisResponse({
    required this.success,
    required this.isFake,
    required this.fakePercentage,
    required this.confidence,
    required this.verdict,
    required this.summary,
    required this.recommendation,
    required this.newsType,
    required this.redFlags,
    required this.trustworthySignals,
  });

  factory AnalysisResponse.fromJson(Map<String, dynamic> json) => _$AnalysisResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AnalysisResponseToJson(this);

  // Calculate confidence score (0.0 to 1.0)
  double get confidenceScore {
    double baseScore = 0.0;

    // 1. Calculate based on fake/real percentage (60% weight)
    double percentageScore = isFake ? fakePercentage / 100 : (100 - fakePercentage) / 100;

    // 2. Calculate based on confidence level (30% weight)
    double confidenceLevelScore = 0.0;
    switch (confidence.toUpperCase()) {
      case 'HIGH':
        confidenceLevelScore = 0.95;
        break;
      case 'MEDIUM':
        confidenceLevelScore = 0.70;
        break;
      case 'LOW':
        confidenceLevelScore = 0.45;
        break;
      default:
        confidenceLevelScore = 0.50;
    }

    // 3. Calculate based on red flags vs trustworthy signals (10% weight)
    double signalScore = 0.5;
    int totalSignals = (redFlags.length + trustworthySignals.length);
    if (totalSignals > 0) {
      if (isFake) {
        // For fake news, more red flags = higher confidence
        signalScore = redFlags.length / totalSignals;
      } else {
        // For real news, more trustworthy signals = higher confidence
        signalScore = trustworthySignals.length / totalSignals;
      }
    }

    // Combine all scores with weights
    double finalScore =
        (percentageScore * 0.6) + (confidenceLevelScore * 0.3) + (signalScore * 0.1);

    // Round to 2 decimal places
    return (finalScore * 100).roundToDouble() / 100;
  }

  // Alternative: Get confidence score as percentage (0-100)
  int get confidencePercentage => (confidenceScore * 100).round();

  // Get credibility level text
  String get credibilityLevel {
    if (confidenceScore >= 0.8) return 'Very High';
    if (confidenceScore >= 0.7) return 'High';
    if (confidenceScore >= 0.6) return 'Good';
    if (confidenceScore >= 0.5) return 'Moderate';
    if (confidenceScore >= 0.4) return 'Low';
    return 'Very Low';
  }

  // Get credibility color based on confidence score
  Color get credibilityColor {
    if (confidenceScore >= 0.7) return Colors.green;
    if (confidenceScore >= 0.5) return Colors.orange;
    return Colors.red;
  }

  // Helper getters
  int get realPercentage => 100 - fakePercentage;

  Color get verdictColor {
    if (verdict.toUpperCase().contains('FAKE')) return Colors.red;
    if (verdict.toUpperCase().contains('REAL')) return Colors.green;
    return Colors.orange;
  }

  IconData get verdictIcon {
    if (verdict.toUpperCase().contains('FAKE')) return Icons.warning_amber_rounded;
    if (verdict.toUpperCase().contains('REAL')) return Icons.verified_rounded;
    return Icons.help_outline_rounded;
  }

  Color get confidenceColor {
    switch (confidence.toUpperCase()) {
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

  IconData get confidenceIcon {
    switch (confidence.toUpperCase()) {
      case 'HIGH':
        return Icons.verified_rounded;
      case 'MEDIUM':
        return Icons.check_circle_outline_rounded;
      case 'LOW':
        return Icons.warning_amber_rounded;
      default:
        return Icons.help_outline_rounded;
    }
  }

  // Get detailed confidence description
  String get confidenceDescription {
    if (confidenceScore >= 0.8) {
      return 'Very high confidence in this analysis result. The verdict is strongly supported by evidence.';
    } else if (confidenceScore >= 0.7) {
      return 'High confidence. Results are likely accurate based on available evidence.';
    } else if (confidenceScore >= 0.6) {
      return 'Good confidence level. Results are reasonably reliable.';
    } else if (confidenceScore >= 0.5) {
      return 'Moderate confidence. Consider verifying with additional sources.';
    } else if (confidenceScore >= 0.4) {
      return 'Low confidence. Results should be treated with caution.';
    } else {
      return 'Very low confidence. We strongly recommend analyzing this content again.';
    }
  }

  // Get recommendation based on confidence score
  String get detailedRecommendation {
    if (confidenceScore >= 0.8) {
      return 'You can confidently share this information. The analysis shows strong evidence.';
    } else if (confidenceScore >= 0.7) {
      return 'This information appears reliable. Share with reasonable confidence.';
    } else if (confidenceScore >= 0.6) {
      return 'The information seems credible but verify with additional sources if possible.';
    } else if (confidenceScore >= 0.5) {
      return 'Exercise caution. The analysis shows mixed signals about credibility.';
    } else if (confidenceScore >= 0.4) {
      return 'Low confidence in this result. Please verify through multiple trusted sources.';
    } else {
      return 'Do not share this information. The analysis indicates very low credibility.';
    }
  }
}
