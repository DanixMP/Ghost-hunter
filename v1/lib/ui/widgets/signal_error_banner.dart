import 'package:flutter/cupertino.dart' show CupertinoIcons;
import 'package:flutter/material.dart';

import '../../app/app_theme.dart';

class SignalErrorBanner extends StatelessWidget {
  const SignalErrorBanner({
    super.key,
    required this.message,
    required this.onRetry,
    required this.onSettings,
    required this.onDismiss,
  });

  final String message;
  final VoidCallback onRetry;
  final VoidCallback? onSettings;
  final VoidCallback onDismiss;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Semantics(
      liveRegion: true,
      child: Material(
        color: scheme.errorContainer,
        borderRadius: BorderRadius.circular(
          Theme.of(context).extension<GhostThemeTokens>()!.panelRadius,
        ),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(CupertinoIcons.wifi_slash, color: scheme.onErrorContainer),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Signal and capture',
                      style: Theme.of(context).textTheme.titleSmall?.copyWith(
                        color: scheme.onErrorContainer,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message,
                      style: TextStyle(color: scheme.onErrorContainer),
                    ),
                    const SizedBox(height: 10),
                    Wrap(
                      spacing: 8,
                      children: [
                        TextButton(
                          onPressed: onRetry,
                          style: TextButton.styleFrom(
                            foregroundColor: scheme.onErrorContainer,
                          ),
                          child: const Text('Retry'),
                        ),
                        if (onSettings != null)
                          TextButton(
                            onPressed: onSettings,
                            style: TextButton.styleFrom(
                              foregroundColor: scheme.onErrorContainer,
                            ),
                            child: const Text('Android settings'),
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: 'Dismiss error',
                onPressed: onDismiss,
                color: scheme.onErrorContainer,
                icon: const Icon(CupertinoIcons.xmark),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
