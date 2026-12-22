import '../../domain/entities/onboarding_page_entity.dart';

/// Data-layer model. Adds (de)serialisation so slides can later come from the
/// backend/remote config without touching the domain or UI.
class OnboardingPageModel extends OnboardingPageEntity {
  const OnboardingPageModel({
    required super.title,
    required super.description,
    required super.illustration,
  });

  factory OnboardingPageModel.fromJson(Map<String, dynamic> json) {
    return OnboardingPageModel(
      title: json['title'] as String,
      description: json['description'] as String,
      illustration: OnboardingIllustration.values.byName(
        json['illustration'] as String,
      ),
    );
  }

  Map<String, dynamic> toJson() => {
        'title': title,
        'description': description,
        'illustration': illustration.name,
      };
}
