// Contest data from the member API.
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/config/app_config.dart';
import '../../../core/network/api_client.dart';
import '../domain/contest_models.dart';

final contestRepositoryProvider =
    Provider<ContestRepository>((ref) => ContestRepository(ref.watch(apiClientProvider)));

class ContestRepository {
  const ContestRepository(this._api);

  final ApiClient _api;

  /// Null when no contest has been published.
  Future<ContestInfo?> current() async {
    final data = await _api.get(AppConfig.currentContestPath);
    return data == null ? null : ContestInfo.fromJson(jsonObject(data));
  }

  Future<void> register(
    String contestId, {
    required String displayName,
    required String genre,
    required String email,
    required String phone,
    required String auditionUrl,
  }) async {
    await _api.post(AppConfig.contestRegistrationsPath(contestId), {
      'displayName': displayName.trim(),
      'genre': genre.trim(),
      'contactEmail': email.trim(),
      'contactPhone': phone.trim(),
      'auditionUrl': auditionUrl.trim(),
      'acceptRules': true,
    });
  }
}
