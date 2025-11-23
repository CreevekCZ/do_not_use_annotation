/// A Dart analyzer plugin that detects @DoNotUse annotations
/// and reports info messages at usage sites, similar to @deprecated.
library;

export 'src/do_not_use_annotation_base.dart';
export 'src/do_not_use_plugin.dart' show createPlugin;
