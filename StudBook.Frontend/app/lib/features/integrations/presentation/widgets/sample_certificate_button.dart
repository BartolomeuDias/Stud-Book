import 'package:flutter/material.dart';

import '../../../../app/di/injector.dart';
import '../../../../core/usecase/usecase.dart';
import '../../../../core/utils/file_save.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_feedback.dart';
import '../../domain/usecases/integration_usecases.dart';
import '../integration_strings.dart';

class SampleCertificateButton extends StatefulWidget {
  const SampleCertificateButton({super.key});

  @override
  State<SampleCertificateButton> createState() => _SampleCertificateButtonState();
}

class _SampleCertificateButtonState extends State<SampleCertificateButton> {
  var _busy = false;

  Future<void> _download() async {
    setState(() => _busy = true);
    final result = await sl<DownloadSampleCertificateUseCase>()(const NoParams());
    if (!mounted) return;
    setState(() => _busy = false);
    result.fold((failure) => showAppSnackBar(context, failure.message), (file) {
      saveBytes(file.bytes, file.filename);
      showAppSnackBar(context, IntegrationStrings.sampleSaved);
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppButton.secondary(
      label: IntegrationStrings.download,
      icon: Icons.download_outlined,
      isLoading: _busy,
      onPressed: _busy ? null : _download,
    );
  }
}
