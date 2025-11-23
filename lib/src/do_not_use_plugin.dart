import 'package:custom_lint_builder/custom_lint_builder.dart';

import 'do_not_use_lint.dart';

PluginBase createPlugin() => _DoNotUsePlugin();

class _DoNotUsePlugin extends PluginBase {
  @override
  List<LintRule> getLintRules(CustomLintConfigs configs) {
    return [DoNotUseLintRule()];
  }
}
