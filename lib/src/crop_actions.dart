/// Commands exposed to custom crop header and bottom bar builders.
///
/// Custom UI should call these callbacks instead of talking to the internal
/// controller directly. This keeps the package free to change its internals.
class CropActions {
  const CropActions({
    required this.cancel,
    required this.save,
    required this.rotateLeft,
    required this.rotateRight,
    required this.flip,
  });

  /// Closes the crop screen without returning a result.
  final void Function() cancel;

  /// Saves the current crop and returns it through the screen navigator.
  final Future<void> Function() save;

  /// Rotates the editable full image 90 degrees counter-clockwise.
  final Future<void> Function() rotateLeft;

  /// Rotates the editable full image 90 degrees clockwise.
  final Future<void> Function() rotateRight;

  /// Mirrors the editable full image horizontally.
  final Future<void> Function() flip;
}
