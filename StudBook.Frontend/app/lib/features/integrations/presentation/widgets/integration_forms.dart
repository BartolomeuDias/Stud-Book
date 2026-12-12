import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../clients/domain/entities/client.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_field.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../../core/widgets/app_tags.dart';
import '../../../horses/domain/entities/horse.dart';
import '../../domain/entities/integration.dart';
import '../bloc/integrations_bloc.dart';
import '../integration_strings.dart';
import 'sample_certificate_button.dart';

class IntegrationForms extends StatelessWidget {
  const IntegrationForms({super.key, required this.state});

  final IntegrationsState state;

  @override
  Widget build(BuildContext context) {
    final busy = state.actionStatus.isSubmitting;
    return Column(
      spacing: AppSpacing.s16,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s16,
          children: [
            Expanded(
              child: _PaymentForm(
                clients: state.clients,
                busy: busy,
                active: state.action == IntegrationAction.payment && busy,
              ),
            ),
            Expanded(
              child: _NoticeForm(
                busy: busy,
                active: state.action == IntegrationAction.notification && busy,
              ),
            ),
          ],
        ),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: AppSpacing.s16,
          children: [
            Expanded(
              child: _BreedForm(
                horses: state.horses,
                busy: busy,
                active: state.action == IntegrationAction.breed && busy,
              ),
            ),
            Expanded(
              child: _SemenForm(
                stallions: state.stallions,
                busy: busy,
                active: state.action == IntegrationAction.semen && busy,
              ),
            ),
          ],
        ),
        const _CertificateCard(),
      ],
    );
  }
}

class _CardFrame extends StatelessWidget {
  const _CardFrame({required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Row(
            children: [
              Expanded(child: Text(title, style: context.text.titleMedium)),
              const DemonstrationBadge(),
            ],
          ),
          child,
        ],
      ),
    );
  }
}

class _PaymentForm extends StatefulWidget {
  const _PaymentForm({required this.clients, required this.busy, required this.active});

  final List<Client> clients;
  final bool busy;
  final bool active;

  @override
  State<_PaymentForm> createState() => _PaymentFormState();
}

class _PaymentFormState extends State<_PaymentForm> {
  final _amount = TextEditingController(text: IntegrationStrings.defaultAmount);
  final _description = TextEditingController(text: IntegrationStrings.defaultDescription);
  String _currency = IntegrationStrings.usd;
  int? _clientId;
  String? _error;

  @override
  void didUpdateWidget(_PaymentForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _clientId ??= widget.clients.firstOrNull?.id;
  }

  @override
  void dispose() {
    _amount.dispose();
    _description.dispose();
    super.dispose();
  }

  void _submit() {
    final amount = double.tryParse(_amount.text.trim());
    if (amount == null || amount <= 0) {
      setState(() => _error = IntegrationStrings.amountInvalid);
      return;
    }
    setState(() => _error = null);
    context.read<IntegrationsBloc>().add(
      PaymentSubmitted(
        PaymentRequest(
          amount: amount,
          currency: _currency,
          description: _description.text,
          clientId: _clientId ?? widget.clients.firstOrNull?.id,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      title: IntegrationStrings.payment,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          Row(
            spacing: AppSpacing.s16,
            children: [
              Expanded(
                child: AppTextField(
                  label: IntegrationStrings.amount,
                  controller: _amount,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[0-9.]'))],
                ),
              ),
              Expanded(
                child: AppDropdown<String>(
                  label: IntegrationStrings.currency,
                  value: _currency,
                  items: const [
                    AppDropdownItem(value: IntegrationStrings.usd, label: IntegrationStrings.usd),
                  ],
                  onChanged: (value) {
                    if (value != null) setState(() => _currency = value);
                  },
                ),
              ),
            ],
          ),
          AppTextField(label: IntegrationStrings.description, controller: _description),
          AppDropdown<int>(
            label: IntegrationStrings.client,
            value: _clientId ?? widget.clients.firstOrNull?.id,
            items: [
              for (final client in widget.clients)
                AppDropdownItem(value: client.id, label: client.name),
            ],
            onChanged: (value) => setState(() => _clientId = value),
          ),
          if (_error != null) Text(_error!, style: context.fields.errorStyle),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: IntegrationStrings.run,
              isLoading: widget.active,
              onPressed: widget.busy ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}

class _NoticeForm extends StatefulWidget {
  const _NoticeForm({required this.busy, required this.active});

  final bool busy;
  final bool active;

  @override
  State<_NoticeForm> createState() => _NoticeFormState();
}

class _NoticeFormState extends State<_NoticeForm> {
  final _email = TextEditingController(text: IntegrationStrings.defaultEmail);
  final _subject = TextEditingController(text: IntegrationStrings.defaultSubject);
  final _body = TextEditingController(text: IntegrationStrings.defaultBody);
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _subject.dispose();
    _body.dispose();
    super.dispose();
  }

  void _submit() {
    if (_email.text.trim().isEmpty || _subject.text.trim().isEmpty) {
      setState(() => _error = IntegrationStrings.emailRequired);
      return;
    }
    setState(() => _error = null);
    context.read<IntegrationsBloc>().add(
      NotificationSubmitted(
        NotificationRequest(recipientEmail: _email.text, subject: _subject.text, body: _body.text),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      title: IntegrationStrings.notification,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          AppTextField(label: IntegrationStrings.email, controller: _email),
          AppTextField(label: IntegrationStrings.subject, controller: _subject),
          AppTextField(label: IntegrationStrings.body, controller: _body, maxLines: 3),
          if (_error != null) Text(_error!, style: context.fields.errorStyle),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: IntegrationStrings.run,
              isLoading: widget.active,
              onPressed: widget.busy ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}

class _BreedForm extends StatefulWidget {
  const _BreedForm({required this.horses, required this.busy, required this.active});

  final List<HorseSummary> horses;
  final bool busy;
  final bool active;

  @override
  State<_BreedForm> createState() => _BreedFormState();
}

class _BreedFormState extends State<_BreedForm> {
  int? _horseId;
  String _action = IntegrationStrings.sync;
  final _registration = TextEditingController();

  @override
  void didUpdateWidget(_BreedForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (_horseId == null && widget.horses.isNotEmpty) _apply(widget.horses.first);
  }

  @override
  void dispose() {
    _registration.dispose();
    super.dispose();
  }

  void _apply(HorseSummary horse) {
    _horseId = horse.id;
    if (_registration.text.trim().isEmpty && horse.registrationNumber != null) {
      _registration.text = horse.registrationNumber!;
    }
  }

  @override
  Widget build(BuildContext context) {
    final selected = _horseId ?? widget.horses.firstOrNull?.id;
    return _CardFrame(
      title: IntegrationStrings.breed,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          AppDropdown<int>(
            label: IntegrationStrings.horse,
            value: selected,
            items: [
              for (final horse in widget.horses)
                AppDropdownItem(value: horse.id, label: horse.name),
            ],
            onChanged: (value) {
              final horse = widget.horses.where((item) => item.id == value).firstOrNull;
              if (horse == null) return;
              setState(() => _apply(horse));
            },
          ),
          AppTextField(
            label: IntegrationStrings.registration,
            controller: _registration,
            monospace: true,
          ),
          AppDropdown<String>(
            label: IntegrationStrings.action,
            value: _action,
            items: const [
              AppDropdownItem(value: IntegrationStrings.sync, label: IntegrationStrings.sync),
              AppDropdownItem(value: IntegrationStrings.lookup, label: IntegrationStrings.lookup),
            ],
            onChanged: (value) {
              if (value != null) setState(() => _action = value);
            },
          ),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: IntegrationStrings.run,
              isLoading: widget.active,
              onPressed: widget.busy
                  ? null
                  : () => context.read<IntegrationsBloc>().add(
                      BreedSubmitted(
                        BreedAssociationRequest(
                          horseId: selected,
                          registrationNumber: _registration.text,
                          action: _action,
                        ),
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }
}

class _SemenForm extends StatefulWidget {
  const _SemenForm({required this.stallions, required this.busy, required this.active});

  final List<HorseSummary> stallions;
  final bool busy;
  final bool active;

  @override
  State<_SemenForm> createState() => _SemenFormState();
}

class _SemenFormState extends State<_SemenForm> {
  int? _stallionId;
  final _address = TextEditingController(text: IntegrationStrings.defaultAddress);
  final _phone = TextEditingController(text: IntegrationStrings.defaultPhone);
  String? _error;

  @override
  void didUpdateWidget(_SemenForm oldWidget) {
    super.didUpdateWidget(oldWidget);
    _stallionId ??= widget.stallions.firstOrNull?.id;
  }

  @override
  void dispose() {
    _address.dispose();
    _phone.dispose();
    super.dispose();
  }

  void _submit() {
    if (_address.text.trim().isEmpty) {
      setState(() => _error = IntegrationStrings.addressRequired);
      return;
    }
    setState(() => _error = null);
    context.read<IntegrationsBloc>().add(
      SemenSubmitted(
        SemenDeliveryRequest(
          stallionId: _stallionId ?? widget.stallions.firstOrNull?.id,
          deliveryAddress: _address.text,
          contactPhone: _phone.text,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return _CardFrame(
      title: IntegrationStrings.semen,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s16,
        children: [
          AppDropdown<int>(
            label: IntegrationStrings.stallion,
            value: _stallionId ?? widget.stallions.firstOrNull?.id,
            items: [
              for (final horse in widget.stallions)
                AppDropdownItem(value: horse.id, label: horse.name),
            ],
            onChanged: (value) => setState(() => _stallionId = value),
          ),
          AppTextField(label: IntegrationStrings.address, controller: _address),
          AppTextField(label: IntegrationStrings.phone, controller: _phone),
          if (_error != null) Text(_error!, style: context.fields.errorStyle),
          Align(
            alignment: Alignment.centerLeft,
            child: AppButton(
              label: IntegrationStrings.run,
              isLoading: widget.active,
              onPressed: widget.busy ? null : _submit,
            ),
          ),
        ],
      ),
    );
  }
}

class _CertificateCard extends StatelessWidget {
  const _CertificateCard();

  @override
  Widget build(BuildContext context) {
    return const _CardFrame(
      title: IntegrationStrings.certificate,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.s16,
        children: [Text(IntegrationStrings.sampleHint), SampleCertificateButton()],
      ),
    );
  }
}
