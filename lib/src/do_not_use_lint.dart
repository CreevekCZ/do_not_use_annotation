// ignore_for_file: deprecated_member_use - this is here to avoid the deprecated member use when using ErrorReporter

import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/token.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/dart/element/element.dart';
import 'package:analyzer/error/listener.dart';
import 'package:custom_lint_builder/custom_lint_builder.dart';

class DoNotUseLintRule extends DartLintRule {
  DoNotUseLintRule() : super(code: _lintCode);

  static const _lintCode = LintCode(
    name: 'do_not_use',
    problemMessage: 'Element is marked with @DoNotUse',
    correctionMessage: 'Consider using an alternative.',
  );

  @override
  void run(CustomLintResolver resolver, ErrorReporter reporter, CustomLintContext context) {
    // Use a visitor pattern to collect all annotated elements first
    context.registry.addCompilationUnit((node) {
      final markedElements = <String, String>{};
      final collector = _AnnotationCollector(markedElements);
      node.visitChildren(collector);

      if (markedElements.isNotEmpty) {
        final checker = _UsageChecker(markedElements, reporter);
        node.visitChildren(checker);
      }
    });
  }
}

class _AnnotationCollector extends RecursiveAstVisitor<void> {
  final Map<String, String> markedElements;

  _AnnotationCollector(this.markedElements);

  void _visitDeclarationWithAnnotation(NodeList<Annotation> metadata, Token nameToken) {
    final description = _getDoNotUseDescription(metadata);
    if (description != null) {
      // Store by name token lexeme for later matching
      markedElements[nameToken.lexeme] = description;
    }
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    _visitDeclarationWithAnnotation(node.metadata, node.name);
    super.visitClassDeclaration(node);
  }

  @override
  void visitEnumDeclaration(EnumDeclaration node) {
    _visitDeclarationWithAnnotation(node.metadata, node.name);
    super.visitEnumDeclaration(node);
  }

  @override
  void visitEnumConstantDeclaration(EnumConstantDeclaration node) {
    _visitDeclarationWithAnnotation(node.metadata, node.name);
    super.visitEnumConstantDeclaration(node);
  }

  @override
  void visitFieldDeclaration(FieldDeclaration node) {
    final description = _getDoNotUseDescription(node.metadata);
    if (description != null) {
      for (final variable in node.fields.variables) {
        markedElements[variable.name.lexeme] = description;
      }
    }
    super.visitFieldDeclaration(node);
  }

  @override
  void visitMethodDeclaration(MethodDeclaration node) {
    _visitDeclarationWithAnnotation(node.metadata, node.name);
    super.visitMethodDeclaration(node);
  }

  @override
  void visitTopLevelVariableDeclaration(TopLevelVariableDeclaration node) {
    final description = _getDoNotUseDescription(node.metadata);
    if (description != null) {
      for (final variable in node.variables.variables) {
        markedElements[variable.name.lexeme] = description;
      }
    }
    super.visitTopLevelVariableDeclaration(node);
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    _visitDeclarationWithAnnotation(node.metadata, node.name);
    super.visitFunctionDeclaration(node);
  }

  @override
  void visitMixinDeclaration(MixinDeclaration node) {
    _visitDeclarationWithAnnotation(node.metadata, node.name);
    super.visitMixinDeclaration(node);
  }

  @override
  void visitExtensionDeclaration(ExtensionDeclaration node) {
    final extName = node.name;
    if (extName != null) {
      _visitDeclarationWithAnnotation(node.metadata, extName);
    }
    super.visitExtensionDeclaration(node);
  }

  String? _getDoNotUseDescription(NodeList<Annotation> metadata) {
    for (final annotation in metadata) {
      final name = annotation.name.name;
      if (name == 'DoNotUse' || name == 'doNotUse') {
        final arguments = annotation.arguments;
        if (arguments != null && arguments.arguments.isNotEmpty) {
          final firstArg = arguments.arguments.first;
          if (firstArg is StringLiteral) {
            return firstArg.stringValue ?? '';
          }
        }
        return '';
      }
    }
    return null;
  }
}

class _UsageChecker extends RecursiveAstVisitor<void> {
  final Map<String, String> markedElements;
  final ErrorReporter reporter;

  _UsageChecker(this.markedElements, this.reporter);

  @override
  void visitSimpleIdentifier(SimpleIdentifier node) {
    if (_isDeclaration(node)) {
      super.visitSimpleIdentifier(node);
      return;
    }

    final element = node.element;
    if (element != null) {
      final elementName = element.name;
      if (elementName != null && markedElements.containsKey(elementName)) {
        _reportUsage(node, elementName, markedElements[elementName]!);
      }
    }

    super.visitSimpleIdentifier(node);
  }

  @override
  void visitPropertyAccess(PropertyAccess node) {
    final element = node.propertyName.element;
    if (element != null) {
      final elementName = element.name;
      if (elementName != null && markedElements.containsKey(elementName)) {
        _reportUsage(node.propertyName, elementName, markedElements[elementName]!);
      } else if (element is PropertyAccessorElement) {
        final variable = element.variable;
        final varName = variable.name;
        if (varName != null && markedElements.containsKey(varName)) {
          _reportUsage(node.propertyName, varName, markedElements[varName]!);
        }
      }
    }

    super.visitPropertyAccess(node);
  }

  @override
  void visitNamedType(NamedType node) {
    final element = node.element;
    if (element != null) {
      final elementName = element.name;
      if (elementName != null && markedElements.containsKey(elementName)) {
        _reportUsage(node, elementName, markedElements[elementName]!);
      }
    }
    super.visitNamedType(node);
  }

  @override
  void visitInstanceCreationExpression(InstanceCreationExpression node) {
    final element = node.staticType?.element;
    if (element != null) {
      final elementName = element.name;
      if (elementName != null && markedElements.containsKey(elementName)) {
        _reportUsage(node.constructorName.type, elementName, markedElements[elementName]!);
      }
    }
    super.visitInstanceCreationExpression(node);
  }

  bool _isDeclaration(SimpleIdentifier node) {
    final parent = node.parent;
    if (parent is ClassDeclaration) return true;
    if (parent is EnumDeclaration) return true;
    if (parent is FunctionDeclaration) return true;
    if (parent is MethodDeclaration) return true;
    if (parent is VariableDeclaration && parent.name == node.token) return true;
    if (parent is EnumConstantDeclaration) return true;
    if (parent is MixinDeclaration) return true;
    if (parent is ExtensionDeclaration) return true;
    if (parent is FieldDeclaration) return true;
    if (parent is PropertyAccess && parent.target == node) return true;
    if (parent is NamedType) return true;
    return false;
  }

  void _reportUsage(AstNode node, String elementName, String description) {
    final message = description.isNotEmpty
        ? 'The $elementName is marked with @DoNotUse: $description'
        : 'The $elementName is marked with @DoNotUse';

    final lintCode = LintCode(
      name: 'do_not_use',
      problemMessage: message,
      correctionMessage: 'Consider using an alternative.',
    );

    reporter.atNode(node, lintCode);
  }
}
