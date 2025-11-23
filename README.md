# do_not_use_annotation

A Dart package that provides `@DoNotUse` and `@doNotUse` annotations to mark elements that should not be used. Similar to `@deprecated`, but shows as INFO messages (like TODOs) instead of warnings, so it won't fail your analyzer or CI builds.

## Features

- ✅ Mark classes, methods, properties, enums, enum values, functions, and variables with `@DoNotUse`
- ✅ Optional description parameter to explain why the element should not be used
- ✅ **Shows as INFO messages in your IDE and Problems tab** (via custom_lint)
- ✅ Does not fail `dart analyze` (INFO level only, not warnings or errors)
- ✅ Works with any Dart or Flutter project
- ✅ Integrated with `custom_lint` for automatic detection

## Installation

Add both packages to your `pubspec.yaml`:

```yaml
dependencies:
  do_not_use_annotation: ^1.0.0

dev_dependencies:
  custom_lint: ^0.8.1
```

Then enable the plugin in your `analysis_options.yaml`:

```yaml
analyzer:
  plugins:
    - custom_lint
```

Then run:

```bash
dart pub get
```

## Usage

### Basic Usage

```dart
import 'package:do_not_use_annotation/do_not_use_annotation.dart';

// Mark a class
@DoNotUse('This class will be removed in v2.0')
class OldClass {
  void oldMethod() {
    print('old');
  }
}

// Mark a property
class MyClass {
  @DoNotUse('Use newProperty instead')
  String oldProperty = 'old';
  
  String newProperty = 'new';
}

// Mark a method
class AnotherClass {
  @DoNotUse('Use newMethod() instead')
  void oldMethod() {}
  
  void newMethod() {}
}

// Mark an enum value
enum Status {
  active,
  @DoNotUse('Use inactive instead')
  disabled,
  inactive,
}

// Mark a function
@DoNotUse('Use newFunction() instead')
void oldFunction() {
  print('old');
}

// Use the constant for simple cases (without description)
@doNotUse
class DeprecatedClass {}
```

### When You Use Marked Elements

When you use any element marked with `@DoNotUse`, you'll see an INFO message in your IDE's Problems tab:

```dart
void main() {
  final old = OldClass(); // ℹ️ INFO: The OldClass is marked with @DoNotUse: This class will be removed in v2.0
  
  final example = MyClass();
  print(example.oldProperty); // ℹ️ INFO: The oldProperty is marked with @DoNotUse: Use newProperty instead
  
  final status = Status.disabled; // ℹ️ INFO: The disabled is marked with @DoNotUse: Use inactive instead
}
```

## How It Works

This package includes a `custom_lint` plugin that:

1. **Scans your code** for `@DoNotUse` annotations
2. **Detects usage** of marked elements
3. **Reports INFO messages** at usage sites (similar to TODO comments)
4. **Does not fail** `dart analyze` or CI builds (INFO level only)

## Comparison with @deprecated

| Feature | @deprecated | @DoNotUse |
|---------|-------------|-----------|
| Marks old code | ✅ | ✅ |
| Optional description | ✅ | ✅ |
| Shows in IDE | ✅ | ✅ |
| Shows in Problems tab | ✅ | ✅ |
| Severity level | WARNING | INFO |
| Fails analyzer by default | ⚠️ Yes (warnings) | ❌ No (info only) |
| Can break CI builds | ⚠️ Yes | ❌ No |
| Use case | Hard deprecation | Soft suggestions |

## Use Cases

- **Soft deprecation**: Mark code you want to phase out without breaking builds
- **Internal APIs**: Mark internal APIs that should not be used by external code
- **Experimental features**: Mark unstable APIs that might change
- **Code review**: Use as documentation during code reviews
- **Migration guides**: Help developers migrate to new APIs gradually

## Troubleshooting

### Plugin not detecting issues

1. Make sure `custom_lint` is in your `dev_dependencies`
2. Ensure `analysis_options.yaml` has the plugin enabled:
   ```yaml
   analyzer:
     plugins:
       - custom_lint
   ```
3. Restart your IDE or run `dart run custom_lint` in terminal
4. Clean your project: `dart pub get` and delete `.dart_tool` folder

### Running custom_lint manually

```bash
cd your_project
dart run custom_lint
```

## Contributing

Contributions are welcome! Please feel free to submit a Pull Request.

## License

MIT License - see LICENSE file for details.
