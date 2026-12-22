import 'package:equatable/equatable.dart';

/// Which visual to show for a slide. The domain layer stays free of Flutter
/// imports, so the presentation layer maps this to an icon/illustration.
enum OnboardingIllustration { contest, aiStudio, rewards }

class OnboardingPageEntity extends Equatable {
  const OnboardingPageEntity({
    required this.title,
    required this.description,
    required this.illustration,
  });

  final String title;
  final String description;
  final OnboardingIllustration illustration;

  @override
  List<Object?> get props => [title, description, illustration];
}
