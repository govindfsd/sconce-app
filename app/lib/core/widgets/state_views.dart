// Every screen has a loading state, an empty state and an error state with a way forward.
import 'package:material_ui/material_ui.dart';

import '../../l10n/gen/app_localizations.dart';
import '../util/messages.dart';

class LoadingView extends StatelessWidget {
  const LoadingView({super.key, this.label});
  final String? label;

  @override
  Widget build(BuildContext context) => Center(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          const CircularProgressIndicator(),
          const SizedBox(height: 16),
          Text(label ?? AppLocalizations.of(context).commonLoading, style: Theme.of(context).textTheme.bodyLarge),
        ]),
      );
}

class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.icon, required this.title, required this.body, this.action, this.onAction});
  final IconData icon;
  final String title, body;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).textTheme;
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 64, color: Theme.of(context).colorScheme.primary),
          const SizedBox(height: 16),
          Text(title, style: t.headlineSmall, textAlign: TextAlign.center),
          const SizedBox(height: 8),
          Text(body, style: t.bodyLarge, textAlign: TextAlign.center),
          if (action != null) ...[
            const SizedBox(height: 24),
            FilledButton(onPressed: onAction, child: Text(action!)),
          ],
        ]),
      ),
    );
  }
}

class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.error, required this.onRetry});
  final Object error;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final l = AppLocalizations.of(context);
    return EmptyView(
      icon: Icons.cloud_off_outlined,
      title: errorMessage(l, error),
      body: '',
      action: l.commonTryAgain,
      onAction: onRetry,
    );
  }
}
