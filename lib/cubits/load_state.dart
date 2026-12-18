enum LoadStatus { idle, loading, loaded, error }

/// A piece of remote data together with its loading status, so every screen
/// can show the loading / error / empty / data states the same way.
class Section<T> {
  const Section({this.status = LoadStatus.idle, this.data, this.error});

  final LoadStatus status;
  final T? data;
  final String? error;

  bool get isLoading => status == LoadStatus.loading;
  bool get hasError => status == LoadStatus.error;
  bool get isLoaded => status == LoadStatus.loaded;

  /// Starts loading but keeps the data already shown (refresh).
  Section<T> toLoading() => Section(status: LoadStatus.loading, data: data);

  Section<T> toLoaded(T value) => Section(status: LoadStatus.loaded, data: value);

  /// Keeps the old data so a failed refresh doesn't blank the screen.
  Section<T> toError(String message) =>
      Section(status: LoadStatus.error, data: data, error: message);
}
