/// Base contract for every use case in the domain layer.
///
/// Each use case does one thing and is called like a function:
/// `await getOnboardingPages(const NoParams())`.
abstract interface class UseCase<T, Params> {
  Future<T> call(Params params);
}

/// Use when a use case needs no input.
class NoParams {
  const NoParams();
}
