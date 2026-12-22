import '../../../../core/usecase/usecase.dart';
import '../entities/auth_session.dart';
import '../entities/social_provider.dart';
import '../repositories/auth_repository.dart';

class SocialLoginParams {
  const SocialLoginParams({required this.provider, this.providerToken});

  final SocialProvider provider;

  /// Token from the Google or Apple SDK. Send it when the SDK is connected.
  final String? providerToken;
}

class SocialLogin implements UseCase<AuthSession, SocialLoginParams> {
  const SocialLogin(this._repository);

  final AuthRepository _repository;

  @override
  Future<AuthSession> call(SocialLoginParams params) => _repository.socialLogin(
        provider: params.provider,
        providerToken: params.providerToken,
      );
}
