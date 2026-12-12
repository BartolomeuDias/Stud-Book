import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/theme/extensions/status_colors.dart';
import '../../../../../core/theme/theme_context.dart';
import '../../../../../core/theme/tokens/app_dimens.dart';
import '../../../../../core/utils/date_format.dart';
import '../../../../../core/utils/load_status.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_feedback.dart';
import '../../../../../core/widgets/app_field.dart';
import '../../../../../core/widgets/app_state_views.dart';
import '../../../../../core/widgets/app_surfaces.dart';
import '../../../../../core/widgets/app_table.dart';
import '../../../../../core/widgets/app_tags.dart';
import '../../../domain/entities/placement.dart';
import '../../horse_strings.dart';
import '../bloc/placements_bloc.dart';

class PlacementsSection extends StatelessWidget {
  const PlacementsSection({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<PlacementsBloc, PlacementsState>(
      listenWhen: (previous, current) =>
          previous.arrival != current.arrival || previous.departure != current.departure,
      listener: (context, state) {
        if (state.arrival == SubmitStatus.success) {
          showAppSnackBar(context, PlacementStrings.arrivalSaved);
        } else if (state.departure == SubmitStatus.success) {
          showAppSnackBar(context, PlacementStrings.departureSaved);
        }
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.surfaces.blockGap,
          children: [
            const AppSectionHeader(mark: '§2', title: PlacementStrings.title),
            if (state.status.isLoading && state.history.isEmpty)
              const AppLoadingView()
            else if (state.status.isFailure && state.history.isEmpty)
              AppErrorView(
                message: state.failure!.message,
                onRetry: () => context.read<PlacementsBloc>().add(const PlacementsRequested()),
              )
            else ...[
              _CurrentPlace(placement: state.current),
              _History(history: state.history),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.s16,
                children: [
                  Expanded(
                    child: _ArrivalForm(
                      locations: state.locations,
                      enabled: state.current == null && !state.isBusy,
                      hint: state.current == null ? null : PlacementStrings.openStay,
                      submitting: state.arrival.isSubmitting,
                      error: state.arrival == SubmitStatus.failure
                          ? state.arrivalFailure?.message
                          : null,
                    ),
                  ),
                  Expanded(
                    child: _DepartureForm(
                      enabled: state.current != null && !state.isBusy,
                      hint: state.current == null ? PlacementStrings.away : null,
                      submitting: state.departure.isSubmitting,
                      error: state.departure == SubmitStatus.failure
                          ? state.departureFailure?.message
                          : null,
                    ),
                  ),
                ],
              ),
            ],
          ],
        );
      },
    );
  }
}

class _CurrentPlace extends StatelessWidget {
  const _CurrentPlace({required this.placement});

  final Placement? placement;

  @override
  Widget build(BuildContext context) {
    final current = placement;
    if (current == null) {
      return const Align(
        alignment: Alignment.centerLeft,
        child: AppStatusBadge(label: HorseStrings.notOnRanch, tone: AppTone.warning),
      );
    }
    return AppCard(
      child: Wrap(
        spacing: AppSpacing.s32,
        runSpacing: AppSpacing.s16,
        children: [
          AppKeyValue(label: PlacementStrings.place, value: current.locationName),
          AppKeyValue(
            label: HorseStrings.columnCategory,
            value: HorseStrings.locationKind(current.locationType),
          ),
          AppKeyValue(
            label: PlacementStrings.arrived,
            value: AppDateFormat.display(current.arrivedOn),
          ),
          AppKeyValue(label: PlacementStrings.origin, value: HorseStrings.orNone(current.origin)),
        ],
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.history});

  final List<Placement> history;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return Text(PlacementStrings.empty, style: context.text.bodyMedium);
    }
    return AppTable(
      columns: const [
        AppTableColumn(label: PlacementStrings.arrived, flex: 2),
        AppTableColumn(label: PlacementStrings.left, flex: 2),
        AppTableColumn(label: PlacementStrings.place, flex: 3),
        AppTableColumn(label: PlacementStrings.origin, flex: 3),
      ],
      rows: [
        for (final item in history)
          AppTableRow(
            cells: [
              Text(AppDateFormat.display(item.arrivedOn), style: context.textStyles.mono),
              Text(
                item.leftOn == null
                    ? PlacementStrings.stillHere
                    : AppDateFormat.display(item.leftOn!),
                style: context.textStyles.mono,
              ),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.locationName),
                  Text(HorseStrings.locationKind(item.locationType), style: context.text.bodySmall),
                ],
              ),
              Text(HorseStrings.orNone(item.origin), overflow: TextOverflow.ellipsis),
            ],
          ),
      ],
    );
  }
}

class _ArrivalForm extends StatefulWidget {
  const _ArrivalForm({
    required this.locations,
    required this.enabled,
    required this.submitting,
    required this.error,
    this.hint,
  });

  final List<RanchLocation> locations;
  final bool enabled;
  final bool submitting;
  final String? error;
  final String? hint;

  @override
  State<_ArrivalForm> createState() => _ArrivalFormState();
}

class _ArrivalFormState extends State<_ArrivalForm> {
  int? _locationId;
  DateTime? _arrivedOn = DateTime.now();
  final _origin = TextEditingController();
  final _notes = TextEditingController();
  String? _localError;

  @override
  void didUpdateWidget(_ArrivalForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _locationId ??= widget.locations.firstOrNull?.id;
  }

  @override
  void dispose() {
    _origin.dispose();
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    final locationId = _locationId ?? widget.locations.firstOrNull?.id;
    final arrivedOn = _arrivedOn;
    if (locationId == null) {
      setState(() => _localError = PlacementStrings.choosePlace);
      return;
    }
    if (arrivedOn == null) {
      setState(() => _localError = PlacementStrings.chooseDate);
      return;
    }
    setState(() => _localError = null);
    context.read<PlacementsBloc>().add(
      ArrivalSubmitted(
        ArrivalEntry(
          locationId: locationId,
          arrivedOn: arrivedOn,
          origin: _origin.text,
          notes: _notes.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.error ?? _localError;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Text(PlacementStrings.arrivalTitle, style: context.text.titleMedium),
          if (widget.hint != null) Text(widget.hint!, style: context.text.bodySmall),
          AppDropdown<int>(
            label: PlacementStrings.location,
            hint: PlacementStrings.locationHint,
            enabled: widget.enabled,
            value: _locationId ?? widget.locations.firstOrNull?.id,
            items: [
              for (final location in widget.locations)
                AppDropdownItem(
                  value: location.id,
                  label: '${location.name} · ${HorseStrings.locationKind(location.type)}',
                ),
            ],
            onChanged: (value) => setState(() => _locationId = value),
          ),
          AppDateField(
            label: PlacementStrings.date,
            value: _arrivedOn,
            firstDate: AppDateFormat.pickerFirst,
            lastDate: AppDateFormat.pickerLast,
            onChanged: (value) => setState(() => _arrivedOn = value),
          ),
          AppTextField(
            label: PlacementStrings.origin,
            hint: PlacementStrings.originHint,
            controller: _origin,
            enabled: widget.enabled,
          ),
          AppTextField(
            label: HorseStrings.notes,
            hint: PlacementStrings.notesHint,
            controller: _notes,
            enabled: widget.enabled,
            maxLines: 2,
          ),
          if (message != null) Text(message, style: context.fields.errorStyle),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: PlacementStrings.submitArrival,
              isLoading: widget.submitting,
              onPressed: widget.enabled ? _submit : null,
            ),
          ),
        ],
      ),
    );
  }
}

class _DepartureForm extends StatefulWidget {
  const _DepartureForm({
    required this.enabled,
    required this.submitting,
    required this.error,
    this.hint,
  });

  final bool enabled;
  final bool submitting;
  final String? error;
  final String? hint;

  @override
  State<_DepartureForm> createState() => _DepartureFormState();
}

class _DepartureFormState extends State<_DepartureForm> {
  DateTime? _leftOn = DateTime.now();
  final _notes = TextEditingController();
  String? _localError;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  void _submit() {
    final leftOn = _leftOn;
    if (leftOn == null) {
      setState(() => _localError = PlacementStrings.chooseDate);
      return;
    }
    setState(() => _localError = null);
    context.read<PlacementsBloc>().add(
      DepartureSubmitted(DepartureEntry(leftOn: leftOn, notes: _notes.text)),
    );
  }

  @override
  Widget build(BuildContext context) {
    final message = widget.error ?? _localError;
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Text(PlacementStrings.departureTitle, style: context.text.titleMedium),
          if (widget.hint != null) Text(widget.hint!, style: context.text.bodySmall),
          AppDateField(
            label: PlacementStrings.date,
            value: _leftOn,
            firstDate: AppDateFormat.pickerFirst,
            lastDate: AppDateFormat.pickerLast,
            onChanged: (value) => setState(() => _leftOn = value),
          ),
          AppTextField(
            label: HorseStrings.notes,
            hint: PlacementStrings.notesHint,
            controller: _notes,
            enabled: widget.enabled,
            maxLines: 2,
          ),
          if (message != null) Text(message, style: context.fields.errorStyle),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: PlacementStrings.submitDeparture,
              isLoading: widget.submitting,
              onPressed: widget.enabled ? _submit : null,
            ),
          ),
        ],
      ),
    );
  }
}
