import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/extensions/status_colors.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../../../core/widgets/app_field.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_table.dart';
import '../../../../core/widgets/app_tags.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';
import '../../../horses/domain/entities/horse.dart';
import '../../domain/entities/breeding_request.dart';
import '../bloc/my_requests_bloc.dart';
import '../request_strings.dart';

class MyRequestsPage extends StatefulWidget {
  const MyRequestsPage({super.key});

  @override
  State<MyRequestsPage> createState() => _MyRequestsPageState();
}

class _MyRequestsPageState extends State<MyRequestsPage> {
  int? _mareId;
  int? _stallionId;
  DateTime _start = RequestPeriods.start;
  DateTime _end = RequestPeriods.end;
  String? _formError;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<MyRequestsBloc, MyRequestsState>(
      listenWhen: (previous, current) => previous.submit != current.submit,
      listener: (context, state) {
        if (state.submit == SubmitStatus.success) {
          showAppSnackBar(context, RequestStrings.submitted);
        }
      },
      builder: (context, state) {
        if (state.status.isLoading && state.requests.isEmpty && state.clientId == null) {
          return const AppLoadingView();
        }
        if (state.status.isFailure && state.clientId == null) {
          return AppErrorView(message: state.failure!.message, onRetry: () => _reload(context));
        }
        return AppPage(
          children: [
            const AppPageHeader(
              overline: RequestStrings.clientOverline,
              title: RequestStrings.clientTitle,
              subtitle: RequestStrings.clientSubtitle,
            ),
            if (state.mares.isEmpty)
              const AppEmptyView(icon: Icons.female, title: RequestStrings.noMares)
            else
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s16,
                  children: [
                    Text(RequestStrings.newRequest, style: context.text.titleMedium),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s16,
                      children: [
                        Expanded(child: _mare(state.mares)),
                        Expanded(child: _stallion(state.stallions)),
                      ],
                    ),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s16,
                      children: [
                        Expanded(
                          child: _date(RequestStrings.from, _start, (value) => _start = value),
                        ),
                        Expanded(child: _date(RequestStrings.to, _end, (value) => _end = value)),
                      ],
                    ),
                    if (_formError != null)
                      Text(
                        _formError!,
                        style: context.text.bodySmall?.copyWith(color: context.colors.error),
                      ),
                    if (state.submitFailure != null)
                      Text(
                        state.submitFailure!.message,
                        style: context.text.bodySmall?.copyWith(color: context.colors.error),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppButton(
                        label: RequestStrings.submit,
                        isLoading: state.submit.isSubmitting,
                        onPressed: state.submit.isSubmitting ? null : () => _submit(context, state),
                      ),
                    ),
                  ],
                ),
              ),
            if (state.requests.isEmpty)
              const AppEmptyView(icon: Icons.assignment_outlined, title: RequestStrings.emptyClient)
            else
              AppTable(
                columns: const [
                  AppTableColumn(label: RequestStrings.mare, flex: 3),
                  AppTableColumn(label: RequestStrings.stallion, flex: 3),
                  AppTableColumn(label: RequestStrings.period, flex: 4),
                  AppTableColumn(label: RequestStrings.status, flex: 4),
                ],
                rows: [
                  for (final request in state.requests)
                    AppTableRow(
                      cells: [
                        Text(request.mareName, style: context.text.titleSmall),
                        Text(request.stallionName),
                        Text(
                          '${AppDateFormat.display(request.periodStart)} – ${AppDateFormat.display(request.periodEnd)}',
                          style: context.textStyles.mono,
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: AppSpacing.s4,
                          children: [
                            AppStatusBadge(
                              label: RequestStrings.label(request.status),
                              tone: _tone(request.status),
                            ),
                            if (request.denialReason != null)
                              Text(request.denialReason!, style: context.text.bodySmall),
                          ],
                        ),
                      ],
                    ),
                ],
              ),
          ],
        );
      },
    );
  }

  void _reload(BuildContext context) {
    final userId = context.read<SessionBloc>().state.user?.id;
    if (userId == null) return;
    context.read<MyRequestsBloc>().add(MyRequestsStarted(userId));
  }

  void _submit(BuildContext context, MyRequestsState state) {
    final clientId = state.clientId;
    final mareId = _mareId;
    final stallionId = _stallionId;
    if (clientId == null || mareId == null || stallionId == null) {
      setState(() => _formError = RequestStrings.missing);
      return;
    }
    if (_end.isBefore(_start)) {
      setState(() => _formError = RequestStrings.periodOrder);
      return;
    }
    setState(() => _formError = null);
    context.read<MyRequestsBloc>().add(
      MyRequestSubmitted(
        BreedingRequestDraft(
          clientId: clientId,
          mareId: mareId,
          stallionId: stallionId,
          periodStart: _start,
          periodEnd: _end,
        ),
      ),
    );
  }

  Widget _mare(List<HorseSummary> mares) => AppDropdown<int>(
    label: RequestStrings.mare,
    hint: RequestStrings.choose,
    value: _mareId,
    items: [for (final horse in mares) AppDropdownItem(value: horse.id, label: horse.name)],
    onChanged: (value) => setState(() => _mareId = value),
  );

  Widget _stallion(List<HorseSummary> stallions) => AppDropdown<int>(
    label: RequestStrings.stallion,
    hint: RequestStrings.choose,
    value: _stallionId,
    items: [for (final horse in stallions) AppDropdownItem(value: horse.id, label: horse.name)],
    onChanged: (value) => setState(() => _stallionId = value),
  );

  Widget _date(String label, DateTime value, ValueChanged<DateTime> onChanged) => AppDateField(
    label: label,
    value: value,
    firstDate: AppDateFormat.pickerFirst,
    lastDate: AppDateFormat.pickerLast,
    onChanged: (next) {
      if (next != null) setState(() => onChanged(next));
    },
  );

  AppTone _tone(BreedingRequestStatus status) => switch (status) {
    BreedingRequestStatus.pending => AppTone.warning,
    BreedingRequestStatus.accepted => AppTone.success,
    BreedingRequestStatus.rejected => AppTone.error,
  };
}
