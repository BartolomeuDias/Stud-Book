import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/app_routes.dart';
import '../../../../core/theme/theme_context.dart';
import '../../../../core/theme/tokens/app_dimens.dart';
import '../../../../core/widgets/app_button.dart';
import '../../../../core/widgets/app_page.dart';
import '../../../../core/widgets/app_surfaces.dart';
import '../../../auth/presentation/bloc/session_bloc.dart';

abstract final class ClientHomeStrings {
  static const overline = 'Client account';
  static const subtitle = 'Book covers for your mares and follow every request from one place.';
  static const requestsTitle = 'My requests';
  static const requestsMessage =
      'Send a cover request for one of your mares, then come back here to see whether it was accepted and why.';
  static const openRequests = 'Open my requests';

  static String greeting(String name) => 'Welcome, $name';
}

class ClientHomePage extends StatelessWidget {
  const ClientHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.select((SessionBloc bloc) => bloc.state.user);
    return AppPage(
      children: [
        AppPageHeader(
          overline: ClientHomeStrings.overline,
          title: ClientHomeStrings.greeting(user?.displayName ?? ''),
          subtitle: ClientHomeStrings.subtitle,
        ),
        AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: AppSpacing.s12,
            children: [
              Text(ClientHomeStrings.requestsTitle, style: context.text.titleMedium),
              Text(ClientHomeStrings.requestsMessage, style: context.text.bodyMedium),
              AppButton(
                label: ClientHomeStrings.openRequests,
                onPressed: () => context.go(AppRoutes.myRequests),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
