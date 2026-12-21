import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/theme_context.dart';
import '../../../../core/utils/load_status.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/utils/date_format.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_field.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_state_views.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../horses/domain/entities/horse.dart';
import '../../domain/entities/pair_check.dart';
import '../bloc/pair_check_bloc.dart';
import '../pair_check_strings.dart';
import '../widgets/pair_check_result.dart';

class PairCheckPage extends StatefulWidget {
  const PairCheckPage({super.key});

  @override
  State<PairCheckPage> createState() => _PairCheckPageState();
}

class _PairCheckPageState extends State<PairCheckPage> {
  int? _stallionId;
  int? _mareId;
  DateTime _plannedOn = PairCheckDefaults.plannedOn;
  String? _formError;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<PairCheckBloc, PairCheckState>(
      builder: (context, state) {
        if (state.catalogStatus.isLoading && state.horses.isEmpty) return const AppLoadingView();
        if (state.catalogStatus.isFailure && state.horses.isEmpty) {
          return AppErrorView(
            message: state.catalogFailure!.message,
            onRetry: () => context.read<PairCheckBloc>().add(const PairCheckStarted()),
          );
        }
        final stallions = PairOptions.stallions(state.horses);
        final mares = PairOptions.mares(state.horses);
        return AppPage(
          children: [
            const AppPageHeader(
              overline: PairCheckStrings.overline,
              title: PairCheckStrings.title,
              subtitle: PairCheckStrings.subtitle,
            ),
            if (stallions.isEmpty || mares.isEmpty)
              const AppEmptyView(icon: Icons.join_inner, title: PairCheckStrings.empty)
            else
              AppCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.s16,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.s16,
                      children: [
                        Expanded(
                          child: _horseField(
                            label: PairCheckStrings.stallion,
                            horses: stallions,
                            value: _stallionId,
                            onChanged: (value) => setState(() => _stallionId = value),
                          ),
                        ),
                        Expanded(
                          child: _horseField(
                            label: PairCheckStrings.mare,
                            horses: mares,
                            value: _mareId,
                            onChanged: (value) => setState(() => _mareId = value),
                          ),
                        ),
                        Expanded(
                          child: AppDateField(
                            label: PairCheckStrings.date,
                            value: _plannedOn,
                            firstDate: AppDateFormat.pickerFirst,
                            lastDate: AppDateFormat.pickerLast,
                            onChanged: (value) {
                              if (value != null) setState(() => _plannedOn = value);
                            },
                          ),
                        ),
                      ],
                    ),
                    if (_formError != null)
                      Text(
                        _formError!,
                        style: context.text.bodySmall?.copyWith(color: context.colors.error),
                      ),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: AppButton(
                        label: PairCheckStrings.check,
                        isLoading: state.checkStatus.isSubmitting,
                        onPressed: state.checkStatus.isSubmitting ? null : () => _submit(context),
                      ),
                    ),
                  ],
                ),
              ),
            if (state.checkStatus == SubmitStatus.failure && state.checkFailure != null)
              AppErrorView(message: state.checkFailure!.message),
            if (state.result != null) PairCheckResultView(result: state.result!),
          ],
        );
      },
    );
  }

  void _submit(BuildContext context) {
    final stallionId = _stallionId;
    final mareId = _mareId;
    if (stallionId == null || mareId == null) {
      setState(() => _formError = PairCheckStrings.missing);
      return;
    }
    setState(() => _formError = null);
    context.read<PairCheckBloc>().add(
      PairCheckSubmitted(
        PairCheckQuery(stallionId: stallionId, mareId: mareId, plannedOn: _plannedOn),
      ),
    );
  }

  Widget _horseField({
    required String label,
    required List<HorseSummary> horses,
    required int? value,
    required ValueChanged<int?> onChanged,
  }) {
    return AppDropdown<int>(
      label: label,
      hint: PairCheckStrings.choose,
      value: value,
      items: [for (final horse in horses) AppDropdownItem(value: horse.id, label: horse.name)],
      onChanged: onChanged,
    );
  }
}
