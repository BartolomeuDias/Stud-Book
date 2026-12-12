import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../../core/network/api_config.dart';
import '../../../../../core/theme/theme_context.dart';
import '../../../../../core/theme/tokens/app_dimens.dart';
import '../../../../../core/widgets/app_button.dart';
import '../../../../../core/widgets/app_feedback.dart';
import '../../../../../core/widgets/brand_mark.dart';
import '../../../domain/entities/horse.dart';
import '../../../domain/entities/horse_image.dart';
import '../../horse_strings.dart';
import '../bloc/horse_details_bloc.dart';

class HorsePortrait extends StatelessWidget {
  const HorsePortrait({
    super.key,
    required this.name,
    required this.imageUrl,
    required this.version,
    required this.uploading,
  });

  final String name;
  final String? imageUrl;
  final int version;
  final bool uploading;

  @override
  Widget build(BuildContext context) {
    final url = imageUrl == null ? null : ApiPaths.mediaUrl(imageUrl!, version: version);
    return SizedBox(
      width: AppSizes.portraitWidth,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.s12,
        children: [
          _Frame(name: name, url: url),
          AppButton.secondary(
            label: url == null ? PortraitStrings.add : PortraitStrings.replace,
            icon: Icons.photo_outlined,
            isLoading: uploading,
            onPressed: uploading ? null : () => _pick(context),
          ),
        ],
      ),
    );
  }

  Future<void> _pick(BuildContext context) async {
    final picked = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['jpg', 'jpeg', 'png', 'webp', 'gif'],
      withData: true,
    );
    if (!context.mounted) return;
    final file = picked?.files.single;
    final bytes = file?.bytes;
    final name = file?.name;
    if (bytes == null || name == null) return;
    final contentType = HorseImageRules.contentTypeFor(name);
    if (contentType == null || bytes.length > HorseImageRules.maxBytes) {
      showAppSnackBar(context, PortraitStrings.unsupported);
      return;
    }
    context.read<HorseDetailsBloc>().add(
      HorseImageUploadRequested(HorseImage(bytes: bytes, filename: name, contentType: contentType)),
    );
  }
}

class _Frame extends StatelessWidget {
  const _Frame({required this.name, required this.url});

  final String name;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final radius = context.surfaces.cardRadius;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: context.colors.surfaceContainerHighest,
        borderRadius: radius,
        border: Border.all(color: context.colors.outlineVariant),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: SizedBox(
          width: AppSizes.portraitWidth,
          height: AppSizes.portraitHeight,
          child: url == null
              ? _NamePlate(name: name)
              : Image.network(
                  url!,
                  fit: BoxFit.cover,
                  errorBuilder: (context, error, stackTrace) => _NamePlate(name: name),
                ),
        ),
      ),
    );
  }
}

class _NamePlate extends StatelessWidget {
  const _NamePlate({required this.name});

  final String name;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.s24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: AppSpacing.s16,
        children: [
          const BrandMark(size: AppSizes.iconHero),
          Text(name, style: context.text.titleLarge, textAlign: TextAlign.center),
          Text(PortraitStrings.empty, style: context.text.bodySmall, textAlign: TextAlign.center),
        ],
      ),
    );
  }
}
