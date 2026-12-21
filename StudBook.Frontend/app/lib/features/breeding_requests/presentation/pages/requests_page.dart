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
import '../../../../core/widgets/app_tabs.dart';
import '../../../../core/widgets/app_tags.dart';
import '../../../pair_check/presentation/widgets/pair_check_result.dart';
import '../../domain/entities/breeding_request.dart';
import '../bloc/staff_requests_bloc.dart';
import '../request_strings.dart';

class RequestsPage extends StatelessWidget {
  const RequestsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<StaffRequestsBloc, StaffRequestsState>(
      builder: (context, state) {
        return AppPage(
          children: [
            const AppPageHeader(
              overline: RequestStrings.staffOverline,
              title: RequestStrings.staffTitle,
              subtitle: RequestStrings.staffSubtitle,
            ),
            if (state.status.isLoading && state.requests.isEmpty)
              const AppLoadingView()
            else if (state.status.isFailure && state.requests.isEmpty)
              AppErrorView(
                message: state.failure!.message,
                onRetry: () => context.read<StaffRequestsBloc>().add(const StaffRequestsStarted()),
              )
            else ...[
              AppTabs(
                tabs: [
                  for (final filter in RequestFilter.values)
                    AppTabItem(
                      label: RequestStrings.filterLabel(filter),
                      count: state.count(filter),
                    ),
                ],
                selectedIndex: RequestFilter.values.indexOf(state.filter),
                onSelected: (index) => context.read<StaffRequestsBloc>().add(
                  StaffRequestsFiltered(RequestFilter.values[index]),
                ),
              ),
              if (state.visible.isEmpty)
                const AppEmptyView(
                  icon: Icons.assignment_outlined,
                  title: RequestStrings.emptyStaff,
                )
              else
                _RequestTable(requests: state.visible, selectedId: state.selectedId),
              if (state.selected != null) _Decision(request: state.selected!, state: state),
            ],
          ],
        );
      },
    );
  }
}

class _RequestTable extends StatelessWidget {
  const _RequestTable({required this.requests, required this.selectedId});

  final List<BreedingRequest> requests;
  final int? selectedId;

  @override
  Widget build(BuildContext context) {
    return AppTable(
      columns: const [
        AppTableColumn(label: RequestStrings.client, flex: 3),
        AppTableColumn(label: RequestStrings.mare, flex: 3),
        AppTableColumn(label: RequestStrings.stallion, flex: 3),
        AppTableColumn(label: RequestStrings.period, flex: 3),
        AppTableColumn(label: RequestStrings.status, flex: 4),
        AppTableColumn(label: RequestStrings.created, flex: 3),
      ],
      rows: [
        for (final request in requests)
          AppTableRow(
            onTap: () => context.read<StaffRequestsBloc>().add(StaffRequestOpened(request.id)),
            cells: [
              Text(
                request.clientName,
                style: request.id == selectedId ? context.text.titleSmall : null,
              ),
              Text(request.mareName),
              Text(request.stallionName),
              Text(_period(request), style: context.textStyles.mono),
              _StatusCell(request: request),
              Text(AppDateFormat.displayInstant(request.createdAt.toIso8601String())),
            ],
          ),
      ],
    );
  }

  String _period(BreedingRequest request) =>
      '${AppDateFormat.display(request.periodStart)} – ${AppDateFormat.display(request.periodEnd)}';
}

class _StatusCell extends StatelessWidget {
  const _StatusCell({required this.request});

  final BreedingRequest request;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: AppSpacing.s4,
      children: [
        AppStatusBadge(label: RequestStrings.label(request.status), tone: _tone(request.status)),
        if (request.denialReason != null)
          Text(request.denialReason!, style: context.text.bodySmall),
        if (request.ruleCode != null)
          Text('${RequestStrings.rule} ${request.ruleCode}', style: context.textStyles.monoSmall),
      ],
    );
  }

  AppTone _tone(BreedingRequestStatus status) => switch (status) {
    BreedingRequestStatus.pending => AppTone.warning,
    BreedingRequestStatus.accepted => AppTone.success,
    BreedingRequestStatus.rejected => AppTone.error,
  };
}

class _Decision extends StatefulWidget {
  const _Decision({required this.request, required this.state});

  final BreedingRequest request;
  final StaffRequestsState state;

  @override
  State<_Decision> createState() => _DecisionState();
}

class _DecisionState extends State<_Decision> {
  final _reason = TextEditingController();
  String? _formError;

  @override
  void didUpdateWidget(_Decision oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.request.id != widget.request.id) {
      _reason.clear();
      _formError = null;
    }
  }

  @override
  void dispose() {
    _reason.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final request = widget.request;
    final state = widget.state;
    final pending = request.status == BreedingRequestStatus.pending;
    final check = state.check;
    final allowed = check?.allowed == true;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Text('${request.mareName} × ${request.stallionName}', style: context.text.titleMedium),
          Text(
            '${request.clientName} · ${AppDateFormat.display(request.periodStart)} – ${AppDateFormat.display(request.periodEnd)}',
            style: context.text.bodyMedium,
          ),
          if (!pending) ...[
            AppStatusBadge(
              label: RequestStrings.label(request.status),
              tone: _tone(request.status),
            ),
            if (request.denialReason != null) Text(request.denialReason!),
            if (request.ruleCode != null)
              Text('${RequestStrings.rule} ${request.ruleCode}', style: context.textStyles.mono),
          ],
          if (pending && state.checkStatus.isLoading) const Text(RequestStrings.checking),
          if (pending && state.checkFailure != null)
            AppErrorView(message: state.checkFailure!.message),
          if (pending && check != null) PairCheckResultView(result: check),
          if (pending && check != null && allowed)
            AppTextField(
              label: RequestStrings.reason,
              hint: RequestStrings.reasonHint,
              controller: _reason,
              error: _formError,
              onChanged: (_) {
                if (_formError != null) setState(() => _formError = null);
              },
            ),
          if (pending && check != null)
            Row(
              spacing: AppSpacing.s12,
              children: [
                AppButton(
                  label: RequestStrings.accept,
                  isLoading: state.decision.isSubmitting,
                  onPressed: !allowed || state.decision.isSubmitting
                      ? null
                      : () => context.read<StaffRequestsBloc>().add(
                          const StaffRequestAcceptRequested(),
                        ),
                ),
                AppButton.secondary(
                  label: RequestStrings.reject,
                  isLoading: state.decision.isSubmitting,
                  onPressed: state.decision.isSubmitting ? null : () => _reject(context, allowed),
                ),
              ],
            ),
          if (state.decisionFailure != null)
            Text(
              state.decisionFailure!.message,
              style: context.text.bodySmall?.copyWith(color: context.colors.error),
            ),
        ],
      ),
    );
  }

  void _reject(BuildContext context, bool allowed) {
    final reason = _reason.text.trim();
    if (allowed && reason.isEmpty) {
      setState(() => _formError = RequestStrings.reasonRequired);
      return;
    }
    context.read<StaffRequestsBloc>().add(
      StaffRequestRejectRequested(reason: reason.isEmpty ? null : reason),
    );
  }

  AppTone _tone(BreedingRequestStatus status) => switch (status) {
    BreedingRequestStatus.pending => AppTone.warning,
    BreedingRequestStatus.accepted => AppTone.success,
    BreedingRequestStatus.rejected => AppTone.error,
  };
}
