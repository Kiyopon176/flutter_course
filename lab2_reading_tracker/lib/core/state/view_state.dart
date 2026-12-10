import '../api/api_exception.dart';

/// What a screen can be in: loading, failed, or loaded with data.
///
/// Sealed, so a `switch` in build must handle all three. "Empty" is not a
/// state of its own: it is [ViewLoaded] with an empty list, and the screen
/// decides how to say so. The subclasses live in this file because a sealed
/// hierarchy has to share one library.
sealed class ViewState<T> {
  const ViewState();
}

final class ViewLoading<T> extends ViewState<T> {
  const ViewLoading();
}

final class ViewFailed<T> extends ViewState<T> {
  const ViewFailed(this.error);

  final ApiException error;
}

final class ViewLoaded<T> extends ViewState<T> {
  const ViewLoaded(this.data);

  final T data;
}
