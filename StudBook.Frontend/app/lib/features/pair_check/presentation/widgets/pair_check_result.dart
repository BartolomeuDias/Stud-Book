import 'package:flutter/material.dart';

import '../../../../core/theme/extensions/status_colors.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_tags.dart';
import '../../domain/entities/pair_check.dart';
import '../pair_check_strings.dart';

class PairCheckResultView extends StatelessWidget {
  const PairCheckResultView({super.key, required this.result});

  final PairCheck result;

  @override
  Widget build(BuildContext context) {
    final violations = result.violations;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: AppSpacing.s4,
                  children: [
                    Text(
                      PairCheckStrings.pair(result.stallionName, result.mareName),
                      style: context.text.titleMedium,
                    ),
                    Text(AppDateFormat.display(result.plannedOn), style: context.textStyles.mono),
                  ],
                ),
              ),
              AppStatusBadge(
                label: result.allowed ? PairCheckStrings.allowed : PairCheckStrings.blocked,
                tone: result.allowed ? AppTone.success : AppTone.error,
              ),
            ],
          ),
          if (violations.isEmpty)
            Text(
              result.allowed
                  ? PairCheckStrings.noViolations
                  : (result.reason ?? PairCheckStrings.blocked),
              style: context.text.bodyMedium,
            )
          else
            for (final violation in violations) _ViolationTile(violation: violation),
          if (violations.isEmpty && result.kinshipDetail != null)
            Text(result.kinshipDetail!, style: context.text.bodyMedium),
        ],
      ),
    );
  }
}

class _ViolationTile extends StatelessWidget {
  const _ViolationTile({required this.violation});

  final PairViolation violation;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s6,
      children: [
        AppTag(label: violation.ruleCode, tone: AppTone.error),
        Text(violation.reason, style: context.text.bodyMedium),
        if (violation.kinshipDetail != null) ...[
          Text(PairCheckStrings.kinship, style: context.text.labelSmall),
          Text(violation.kinshipDetail!, style: context.text.bodyMedium),
        ],
      ],
    );
  }
}
