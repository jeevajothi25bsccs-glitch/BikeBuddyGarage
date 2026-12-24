import 'service_reminder.dart';
import 'vehicle.dart';

class GuideStep {
  const GuideStep({required this.title, required this.detail});

  final String title;
  final String detail;

  Map<String, dynamic> toJson() => <String, dynamic>{
        'title': title,
        'detail': detail,
      };

  factory GuideStep.fromJson(Map<String, dynamic> json) => GuideStep(
        title: json['title'] as String? ?? '',
        detail: json['detail'] as String? ?? '',
      );
}

class HowToGuide {
  const HowToGuide({
    required this.id,
    required this.title,
    required this.category,
    required this.supportedTypes,
    required this.difficulty,
    required this.durationMin,
    required this.estSavingAmount,
    required this.videoUrl,
    required this.tools,
    required this.steps,
    required this.summary,
  });

  final String id;
  final String title;
  final ServiceCategory category;
  final List<VehicleType> supportedTypes;
  final String difficulty;
  final int durationMin;
  final double estSavingAmount;
  final String videoUrl;
  final List<String> tools;
  final List<GuideStep> steps;
  final String summary;

  bool supports(VehicleType type) => supportedTypes.contains(type);
}
