## 1.0.0

- Initial release with full custom_lint support
- Provides `@DoNotUse` annotation class with optional description parameter
- Provides `@doNotUse` constant for simple usage without description
- Can be applied to classes, methods, properties, enums, enum values, functions, and variables
- Integrated with `custom_lint` for automatic detection of usage
- Shows INFO messages in IDE and Problems tab (does not fail analyzer)
- Detects usage of annotated elements and reports with configurable messages
