import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/extensions/status_colors.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_field.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_table.dart';
import '../../../../core/widgets/app_tags.dart';
import '../../../horses/presentation/horse_strings.dart';
import '../../../integrations/presentation/widgets/sample_certificate_button.dart';
import '../../domain/entities/movement_report.dart';
import '../bloc/movements_bloc.dart';
import '../movement_strings.dart';

class MovementsPage extends StatelessWidget {
  const MovementsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MovementsBloc, MovementsState>(
      builder: (context, state) {
        return AppPage(
          children: [
            const AppPageHeader(
              overline: MovementStrings.overline,
              title: MovementStrings.title,
              subtitle: MovementStrings.subtitle,
              actions: [SampleCertificateButton(), DemonstrationBadge()],
            ),
            _PeriodBar(state: state),
            if (state.status.isLoading && state.report == null)
              const AppLoadingView()
            else if (state.status.isFailure && state.report == null)
              AppErrorView(
                message: state.failure!.message,
                onRetry: () => _load(context, state.from, state.to),
              )
            else if (state.report != null) ...[
              _HorseTable(stays: state.report!.horses),
              _ContactTable(contacts: state.report!.contacts),
            ],
          ],
        );
      },
    );
  }
}

class _PeriodBar extends StatelessWidget {
  const _PeriodBar({required this.state});

  final MovementsState state;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Wrap(
            spacing: AppSpacing.s8,
            runSpacing: AppSpacing.s8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              AppButton.small(
                label: MovementStrings.spring,
                selected: _samePeriod(state, MovementPeriods.springFrom, MovementPeriods.springTo),
                onPressed: () =>
                    _load(context, MovementPeriods.springFrom, MovementPeriods.springTo),
              ),
              AppButton.small(
                label: MovementStrings.year,
                selected: _samePeriod(state, MovementPeriods.yearFrom, MovementPeriods.yearTo),
                onPressed: () => _load(context, MovementPeriods.yearFrom, MovementPeriods.yearTo),
              ),
            ],
          ),
          LayoutBuilder(
            builder: (context, constraints) {
              final from = AppDateField(
                label: MovementStrings.from,
                value: state.from,
                firstDate: AppDateFormat.pickerFirst,
                lastDate: AppDateFormat.pickerLast,
                onChanged: (value) {
                  if (value != null) _load(context, value, state.to);
                },
              );
              final to = AppDateField(
                label: MovementStrings.to,
                value: state.to,
                firstDate: AppDateFormat.pickerFirst,
                lastDate: AppDateFormat.pickerLast,
                onChanged: (value) {
                  if (value != null) _load(context, state.from, value);
                },
              );
              final show = AppButton(
                label: MovementStrings.show,
                isLoading: state.status.isLoading,
                onPressed: state.status.isLoading
                    ? null
                    : () => _load(context, state.from, state.to),
              );
              if (constraints.maxWidth < 680) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s16,
                  children: [
                    from,
                    to,
                    Align(alignment: Alignment.centerLeft, child: show),
                  ],
                );
              }
              return Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                spacing: AppSpacing.s16,
                children: [
                  Expanded(child: from),
                  Expanded(child: to),
                  show,
                ],
              );
            },
          ),
        ],
      ),
    );
  }
}

void _load(BuildContext context, DateTime from, DateTime to) {
  context.read<MovementsBloc>().add(MovementsRequested(from: from, to: to));
}

bool _samePeriod(MovementsState state, DateTime from, DateTime to) =>
    _sameDay(state.from, from) && _sameDay(state.to, to);

bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

class _HorseTable extends StatelessWidget {
  const _HorseTable({required this.stays});

  final List<RanchStay> stays;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Text(MovementStrings.horses, style: context.text.titleLarge),
        if (stays.isEmpty)
          Text(MovementStrings.emptyHorses, style: context.text.bodyMedium)
        else
          AppTable(
            columns: const [
              AppTableColumn(label: MovementStrings.horse, flex: 3),
              AppTableColumn(label: MovementStrings.category, flex: 3),
              AppTableColumn(label: MovementStrings.origin, flex: 3),
              AppTableColumn(label: MovementStrings.arrived, flex: 2),
              AppTableColumn(label: MovementStrings.left, flex: 2),
              AppTableColumn(label: MovementStrings.stay, flex: 2),
              AppTableColumn(label: MovementStrings.contacts, flex: 2),
            ],
            rows: [
              for (final stay in stays)
                AppTableRow(
                  cells: [
                    Text(stay.horseName, style: context.text.titleSmall),
                    AppTag(
                      label: HorseStrings.category(stay.category),
                      tone: HorseStrings.categoryTone(stay.category),
                    ),
                    Text(HorseStrings.orNone(stay.origin), overflow: TextOverflow.ellipsis),
                    Text(AppDateFormat.display(stay.arrivedOn), style: context.textStyles.mono),
                    Text(
                      stay.leftOn == null ? HorseStrings.none : AppDateFormat.display(stay.leftOn!),
                      style: context.textStyles.mono,
                    ),
                    AppStatusBadge(
                      label: stay.isStillOnRanch ? MovementStrings.onRanch : MovementStrings.closed,
                      tone: stay.isStillOnRanch ? AppTone.success : AppTone.neutral,
                    ),
                    AppTag(
                      label: MovementStrings.contactsCount(stay.contactCount),
                      tone: AppTone.info,
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

class _ContactTable extends StatelessWidget {
  const _ContactTable({required this.contacts});

  final List<HorseContact> contacts;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Text(MovementStrings.contacts, style: context.text.titleLarge),
        if (contacts.isEmpty)
          Text(MovementStrings.emptyContacts, style: context.text.bodyMedium)
        else
          AppTable(
            columns: const [
              AppTableColumn(label: MovementStrings.kind, flex: 2),
              AppTableColumn(label: MovementStrings.pair, flex: 4),
              AppTableColumn(label: MovementStrings.place, flex: 3),
              AppTableColumn(label: MovementStrings.dates, flex: 3),
            ],
            rows: [
              for (final contact in contacts)
                AppTableRow(
                  cells: [
                    AppTag(
                      label: contact.kind == ContactKind.mating
                          ? MovementStrings.mating
                          : MovementStrings.shared,
                      tone: contact.kind == ContactKind.mating
                          ? AppTone.primary
                          : AppTone.secondary,
                    ),
                    Text('${contact.horseName} · ${contact.otherHorseName}'),
                    Text(
                      HorseStrings.orNone(contact.locationName),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      '${AppDateFormat.display(contact.from)} – ${AppDateFormat.display(contact.to)}',
                      style: context.textStyles.mono,
                    ),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}
