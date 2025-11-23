/// Annotation to mark elements that should not be used.
///
/// This annotation can be applied to classes, properties, methods, enums, etc.
/// When used, it will generate a diagnostic message (info, warning, or error)
/// depending on the configuration in analysis_options.yaml.
///
/// Example:
/// ```dart
/// @DoNotUse('This class is deprecated')
/// class OldClass {}
///
/// @doNotUse
/// class AnotherOldClass {}
/// ```
class DoNotUse {
  /// Optional description explaining why the element should not be used.
  final String description;

  /// Creates a [DoNotUse] annotation with an optional description.
  const DoNotUse([this.description = '']);
}

/// Constant annotation for the lowercase variant.
///
/// Example:
/// ```dart
/// @doNotUse
/// class OldClass {}
/// ```
const doNotUse = DoNotUse();
