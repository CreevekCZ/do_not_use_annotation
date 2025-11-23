import 'package:do_not_use_annotation/do_not_use_annotation.dart';

// Example: Using @DoNotUse annotation on a class
@DoNotUse('This class is deprecated and will be removed in the next version.')
class OldClass {
  void oldMethod() {
    print('This is an old method');
  }
}

// Example: Using @DoNotUse annotation on a property
class ExampleClass {
  @DoNotUse('Use newProperty instead')
  String oldProperty = 'old';

  String newProperty = 'new';
}

// Example: Using @DoNotUse annotation on a method
class AnotherClass {
  @DoNotUse('This method is no longer supported')
  void deprecatedMethod() {
    // Implementation
  }
}

// Example: Using @doNotUse (lowercase constant) annotation
@doNotUse
class AnotherOldClass {
  // This class should not be used
}

// Example: Using @DoNotUse on an enum
@DoNotUse('Use NewEnum instead')
enum OldEnum { value1, value2 }

// Example: Using @DoNotUse on enum values
enum Status {
  active,
  @DoNotUse('Use inactive instead')
  disabled,
  inactive,
}

// Example: Using @DoNotUse on top-level variables
@DoNotUse('Use newGlobalVariable instead')
int oldGlobalVariable = 42;

int newGlobalVariable = 24;

// Example: Using @DoNotUse on functions
@DoNotUse('Use newFunction() instead')
void oldFunction() {
  print('This is an old function');
}

void newFunction() {
  print('This is the new function');
}

// Example: Using @DoNotUse on mixins
@DoNotUse('Use NewMixin instead')
mixin OldMixin {
  void oldMixinMethod() {}
}

// Example: Using @DoNotUse on extensions
@DoNotUse('Use NewExtension instead')
extension OldExtension on String {
  String oldMethod() => 'old';
}

void main() {
  // These usages will trigger diagnostics based on the configured severity
  final old = OldClass(); // Diagnostic: class is marked with @DoNotUse
  old.oldMethod();

  final example = ExampleClass();
  print(example.oldProperty); // Diagnostic: property is marked with @DoNotUse

  final status = Status.disabled; // Diagnostic: enum value is marked with @DoNotUse
  print(status);

  print(oldGlobalVariable); // Diagnostic: variable is marked with @DoNotUse
  oldFunction(); // Diagnostic: function is marked with @DoNotUse

  // These should not trigger diagnostics
  print(example.newProperty);
  print(newGlobalVariable);
  newFunction();
}
