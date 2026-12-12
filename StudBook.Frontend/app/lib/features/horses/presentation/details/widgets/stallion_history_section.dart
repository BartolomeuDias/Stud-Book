import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/theme_context.dart';
import '../../../../../core/theme/tokens/app_dimens.dart';
import '../../../../../core/utils/date_format.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_state_views.dart';
import '../../../../../core/widgets/app_surfaces.dart';
import '../../../../../core/widgets/app_table.dart';
import '../../../../integrations/presentation/widgets/sample_certificate_button.dart';
import '../../../domain/entities/horse_record.dart';
import '../../../domain/entities/stallion_history.dart';
import '../../horse_strings.dart';
import '../bloc/stallion_history_bloc.dart';

class StallionHistorySection extends StatelessWidget {
  const StallionHistorySection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StallionHistoryBloc, StallionHistoryState>(
      builder: (context, state) {
        final history = state.history;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.surfaces.blockGap,
          children: [
            const AppSectionHeader(
              mark: '§4',
              title: StallionHistoryStrings.title,
              trailing: SampleCertificateButton(),
            ),
            Wrap(
              spacing: AppSpacing.s8,
              runSpacing: AppSpacing.s8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                for (final season in StallionHistorySeasons.choices)
                  season == state.season
                      ? AppButton.small(
                          label: StallionHistoryStrings.seasonLabel(season),
                          onPressed: () => _select(context, season),
                        )
                      : AppButton.tertiary(
                          label: StallionHistoryStrings.seasonLabel(season),
                          onPressed: () => _select(context, season),
                        ),
              ],
            ),
            if (state.status.isLoading && history == null)
              const AppLoadingView()
            else if (state.status.isFailure && history == null)
              AppErrorView(
                message: state.failure!.message,
                onRetry: () => _select(context, state.season),
              )
            else if (history != null) ...[
              Text(
                StallionHistoryStrings.count(history.matingCount, history.season),
                style: context.text.titleMedium,
              ),
              Text(StallionHistoryStrings.hint, style: context.text.bodySmall),
              _MatingTable(history: history),
              _RecordBlock(title: StallionHistoryStrings.incidents, records: history.incidents),
              _RecordBlock(title: StallionHistoryStrings.conditions, records: history.conditions),
            ],
          ],
        );
      },
    );
  }

  void _select(BuildContext context, int season) {
    context.read<StallionHistoryBloc>().add(StallionHistoryRequested(season));
  }
}

class _MatingTable extends StatelessWidget {
  const _MatingTable({required this.history});

  final StallionHistory history;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Text(StallionHistoryStrings.matings, style: context.text.titleSmall),
        if (history.matings.isEmpty)
          Text(StallionHistoryStrings.none, style: context.text.bodyMedium)
        else
          AppTable(
            columns: const [
              AppTableColumn(label: StallionHistoryStrings.mare, flex: 3),
              AppTableColumn(label: StallionHistoryStrings.date, flex: 2),
              AppTableColumn(label: StallionHistoryStrings.notes, flex: 4),
            ],
            rows: [
              for (final mating in history.matings)
                AppTableRow(
                  cells: [
                    Text(mating.mareName),
                    Text(AppDateFormat.display(mating.servedOn), style: context.textStyles.mono),
                    Text(HorseStrings.orNone(mating.notes), overflow: TextOverflow.ellipsis),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

class _RecordBlock extends StatelessWidget {
  const _RecordBlock({required this.title, required this.records});

  final String title;
  final List<HorseRecord> records;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Text(title, style: context.text.titleSmall),
        if (records.isEmpty)
          Text(StallionHistoryStrings.none, style: context.text.bodyMedium)
        else
          AppTable(
            columns: const [
              AppTableColumn(label: StallionHistoryStrings.date, flex: 2),
              AppTableColumn(label: StallionHistoryStrings.summary, flex: 3),
              AppTableColumn(label: StallionHistoryStrings.notes, flex: 4),
            ],
            rows: [
              for (final record in records)
                AppTableRow(
                  cells: [
                    Text(AppDateFormat.display(record.recordedOn), style: context.textStyles.mono),
                    Text(record.summary, overflow: TextOverflow.ellipsis),
                    Text(HorseStrings.orNone(record.notes), overflow: TextOverflow.ellipsis),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}
