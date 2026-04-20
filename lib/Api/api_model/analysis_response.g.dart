// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'analysis_response.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

AnalysisResponse _$AnalysisResponseFromJson(Map<String, dynamic> json) =>
    AnalysisResponse(
      success: json['success'] as bool,
      isFake: json['is_fake'] as bool,
      fakePercentage: (json['fake_percentage'] as num).toInt(),
      confidence: json['confidence'] as String,
      verdict: json['verdict'] as String,
      summary: json['summary'] as String,
      recommendation: json['recommendation'] as String,
      newsType: json['news_type'] as String,
      redFlags: (json['red_flags'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
      trustworthySignals: (json['trustworthy_signals'] as List<dynamic>)
          .map((e) => e as String)
          .toList(),
    );

Map<String, dynamic> _$AnalysisResponseToJson(AnalysisResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'is_fake': instance.isFake,
      'fake_percentage': instance.fakePercentage,
      'confidence': instance.confidence,
      'verdict': instance.verdict,
      'summary': instance.summary,
      'recommendation': instance.recommendation,
      'news_type': instance.newsType,
      'red_flags': instance.redFlags,
      'trustworthy_signals': instance.trustworthySignals,
    };
