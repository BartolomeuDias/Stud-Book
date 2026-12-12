import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/extensions/status_colors.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_table.dart';
import '../../domain/entities/integration.dart';
import '../bloc/integrations_bloc.dart';
import '../integration_strings.dart';
import '../widgets/integration_forms.dart';

class IntegrationsPage extends StatelessWidget {
  const IntegrationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IntegrationsBloc, IntegrationsState>(
      builder: (context, state) {
        return AppPage(
          children: [
            const AppPageHeader(
              overline: IntegrationStrings.overline,
              title: IntegrationStrings.title,
              subtitle: IntegrationStrings.subtitle,
            ),
            if (state.actionStatus == SubmitStatus.failure && state.actionFailure != null)
              AppBanner(
                tone: AppTone.error,
                title: StateViewStrings.errorTitle,
                message: state.actionFailure!.message,
              ),
            if (state.status.isLoading)
              const AppLoadingView()
            else if (state.status.isFailure)
              AppErrorView(
                message: state.failure!.message,
                onRetry: () => context.read<IntegrationsBloc>().add(const IntegrationsRequested()),
              )
            else ...[
              IntegrationForms(state: state),
              _Response(call: state.lastCall),
              _Notices(notices: state.notices),
              _Log(entries: state.log),
            ],
          ],
        );
      },
    );
  }
}

class _Response extends StatelessWidget {
  const _Response({required this.call});

  final StubCall? call;

  @override
  Widget build(BuildContext context) {
    final value = call;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Text(IntegrationStrings.response, style: context.text.titleLarge),
        if (value == null)
          Text(IntegrationStrings.responseEmpty, style: context.text.bodyMedium)
        else
          AppCard(
            child: Wrap(
              spacing: AppSpacing.s32,
              runSpacing: AppSpacing.s16,
              children: [
                AppKeyValue(
                  label: IntegrationStrings.demoMode,
                  value: value.demoMode ? IntegrationStrings.yes : IntegrationStrings.no,
                ),
                AppKeyValue(label: IntegrationStrings.service, value: value.service),
                AppKeyValue(label: IntegrationStrings.status, value: value.status),
                AppKeyValue(label: IntegrationStrings.message, value: value.message),
              ],
            ),
          ),
      ],
    );
  }
}

class _Notices extends StatelessWidget {
  const _Notices({required this.notices});

  final List<DemoNotice> notices;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Text(IntegrationStrings.notices, style: context.text.titleLarge),
        Text(IntegrationStrings.noticesHint, style: context.text.bodySmall),
        if (notices.isEmpty)
          Text(IntegrationStrings.emptyNotices, style: context.text.bodyMedium)
        else
          AppTable(
            columns: const [
              AppTableColumn(label: IntegrationStrings.when, flex: 3),
              AppTableColumn(label: IntegrationStrings.to, flex: 3),
              AppTableColumn(label: IntegrationStrings.subject, flex: 3),
              AppTableColumn(label: IntegrationStrings.body, flex: 4),
            ],
            rows: [
              for (final notice in notices)
                AppTableRow(
                  cells: [
                    Text(
                      AppDateFormat.displayInstant(notice.createdAt),
                      style: context.textStyles.mono,
                    ),
                    Text(notice.recipientEmail, overflow: TextOverflow.ellipsis),
                    Text(notice.subject, overflow: TextOverflow.ellipsis),
                    Text(notice.body, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}

class _Log extends StatelessWidget {
  const _Log({required this.entries});

  final List<StubLogEntry> entries;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.s12,
      children: [
        Text(IntegrationStrings.log, style: context.text.titleLarge),
        if (entries.isEmpty)
          Text(IntegrationStrings.emptyLog, style: context.text.bodyMedium)
        else
          AppTable(
            columns: const [
              AppTableColumn(label: IntegrationStrings.when, flex: 3),
              AppTableColumn(label: IntegrationStrings.service, flex: 2),
              AppTableColumn(label: IntegrationStrings.status, flex: 2),
              AppTableColumn(label: IntegrationStrings.detail, flex: 5),
            ],
            rows: [
              for (final entry in entries)
                AppTableRow(
                  cells: [
                    Text(
                      AppDateFormat.displayInstant(entry.createdAt),
                      style: context.textStyles.mono,
                    ),
                    Text(entry.serviceKey, overflow: TextOverflow.ellipsis),
                    Text(entry.resultStatus, overflow: TextOverflow.ellipsis),
                    Text(entry.resultDetail, maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ),
            ],
          ),
      ],
    );
  }
}
