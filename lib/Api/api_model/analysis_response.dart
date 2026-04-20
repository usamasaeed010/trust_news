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

  factory AnalysisResponse.fromJson(Map<String, dynamic> json) =>
      _$AnalysisResponseFromJson(json);

  Map<String, dynamic> toJson() => _$AnalysisResponseToJson(this);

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
}