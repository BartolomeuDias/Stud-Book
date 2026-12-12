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
import '../../../domain/entities/horse.dart';
import '../../../domain/entities/horse_record.dart';
import '../../horse_strings.dart';
import '../bloc/records_bloc.dart';

class JournalSection extends StatelessWidget {
  const JournalSection({super.key, required this.sex});

  final HorseSex sex;

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<RecordsBloc, RecordsState>(
      listenWhen: (previous, current) => previous.submit != current.submit,
      listener: (context, state) {
        if (state.submit == SubmitStatus.success) showAppSnackBar(context, JournalStrings.saved);
      },
      builder: (context, state) {
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: context.surfaces.blockGap,
          children: [
            const AppSectionHeader(mark: '§3', title: JournalStrings.title),
            if (state.status.isLoading && state.records.isEmpty)
              const AppLoadingView()
            else if (state.status.isFailure && state.records.isEmpty)
              AppErrorView(
                message: state.failure!.message,
                onRetry: () => context.read<RecordsBloc>().add(const RecordsRequested()),
              )
            else ...[
              _RecordForm(
                sex: sex,
                submitting: state.submit.isSubmitting,
                error: state.submit == SubmitStatus.failure ? state.submitFailure?.message : null,
              ),
              _History(records: state.records),
            ],
          ],
        );
      },
    );
  }
}

class _RecordForm extends StatefulWidget {
  const _RecordForm({required this.sex, required this.submitting, required this.error});

  final HorseSex sex;
  final bool submitting;
  final String? error;

  @override
  State<_RecordForm> createState() => _RecordFormState();
}

class _RecordFormState extends State<_RecordForm> {
  late HorseRecordType _type;
  DateTime? _recordedOn = DateTime.now();
  DateTime? _validUntil;
  final _summary = TextEditingController();
  final _notes = TextEditingController();
  String? _localError;

  @override
  void initState() {
    super.initState();
    _type = widget.sex == HorseSex.mare ? HorseRecordType.readiness : HorseRecordType.incident;
  }

  @override
  void dispose() {
    _summary.dispose();
    _notes.dispose();
    super.dispose();
  }

  List<HorseRecordType> get _types => widget.sex == HorseSex.mare
      ? HorseRecordType.values
      : const [HorseRecordType.incident, HorseRecordType.condition];

  void _submit() {
    final recordedOn = _recordedOn;
    if (recordedOn == null) {
      setState(() => _localError = PlacementStrings.chooseDate);
      return;
    }
    if (_summary.text.trim().isEmpty) {
      setState(() => _localError = JournalStrings.required);
      return;
    }
    setState(() => _localError = null);
    context.read<RecordsBloc>().add(
      RecordSubmitted(
        HorseRecordDraft(
          type: _type,
          recordedOn: recordedOn,
          summary: _summary.text,
          notes: _notes.text,
          validUntil: _type == HorseRecordType.readiness ? _validUntil : null,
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
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s16,
            children: [
              Expanded(
                child: AppDropdown<HorseRecordType>(
                  label: JournalStrings.type,
                  value: _type,
                  helper: widget.sex == HorseSex.mare ? null : JournalStrings.mareOnly,
                  items: [
                    for (final type in _types)
                      AppDropdownItem(value: type, label: JournalStrings.typeLabel(type)),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _type = value);
                  },
                ),
              ),
              Expanded(
                child: AppDateField(
                  label: JournalStrings.date,
                  value: _recordedOn,
                  firstDate: AppDateFormat.pickerFirst,
                  lastDate: AppDateFormat.pickerLast,
                  onChanged: (value) => setState(() => _recordedOn = value),
                ),
              ),
            ],
          ),
          AppTextField(
            label: JournalStrings.summary,
            hint: JournalStrings.summaryHint,
            controller: _summary,
          ),
          AppTextField(
            label: JournalStrings.notes,
            hint: JournalStrings.notesHint,
            controller: _notes,
            maxLines: 2,
          ),
          if (_type == HorseRecordType.readiness)
            AppDateField(
              label: JournalStrings.validUntil,
              value: _validUntil,
              firstDate: AppDateFormat.pickerFirst,
              lastDate: AppDateFormat.pickerLast,
              onChanged: (value) => setState(() => _validUntil = value),
            ),
          if (message != null) Text(message, style: context.fields.errorStyle),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: JournalStrings.save,
              isLoading: widget.submitting,
              onPressed: widget.submitting ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}

class _History extends StatelessWidget {
  const _History({required this.records});

  final List<HorseRecord> records;

  @override
  Widget build(BuildContext context) {
    if (records.isEmpty) return Text(JournalStrings.empty, style: context.text.bodyMedium);
    return AppTable(
      columns: const [
        AppTableColumn(label: JournalStrings.columnWhen, flex: 2),
        AppTableColumn(label: JournalStrings.columnType, flex: 2),
        AppTableColumn(label: JournalStrings.columnSummary, flex: 3),
        AppTableColumn(label: JournalStrings.columnNotes, flex: 3),
        AppTableColumn(label: JournalStrings.columnUntil, flex: 2),
      ],
      rows: [
        for (final record in records)
          AppTableRow(
            cells: [
              Text(AppDateFormat.display(record.recordedOn), style: context.textStyles.mono),
              AppTag(label: JournalStrings.typeLabel(record.type), tone: _tone(record.type)),
              Text(record.summary, overflow: TextOverflow.ellipsis),
              Text(HorseStrings.orNone(record.notes), overflow: TextOverflow.ellipsis),
              Text(
                record.validUntil == null
                    ? HorseStrings.none
                    : AppDateFormat.display(record.validUntil!),
                style: context.textStyles.mono,
              ),
            ],
          ),
      ],
    );
  }

  AppTone _tone(HorseRecordType type) => switch (type) {
    HorseRecordType.readiness => AppTone.success,
    HorseRecordType.incident => AppTone.warning,
    HorseRecordType.condition => AppTone.info,
  };
}
