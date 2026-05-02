import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/connectivity_service.dart';

class NoInternetBanner extends StatelessWidget {
  final VoidCallback? onRetry;
  const NoInternetBanner({super.key, this.onRetry});

  @override
  Widget build(BuildContext context) {
    if (ConnectivityService.instance.isOnline) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);

    return Semantics(
      label: l10n.noInternetTitle,
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppTheme.stressOrange.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: AppTheme.stressOrange.withValues(alpha: 0.3),
          ),
        ),
        child: Row(
          children: [
            const Icon(Icons.wifi_off_rounded,
                color: AppTheme.stressOrange, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    l10n.noInternetTitle,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 13,
                      color: AppTheme.stressOrange,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    l10n.noInternetBody,
                    style: TextStyle(
                      fontSize: 11,
                      color: Colors.grey.shade400,
                      height: 1.4,
                    ),
                  ),
                ],
              ),
            ),
            if (onRetry != null)
              IconButton(
                onPressed: onRetry,
                icon: const Icon(Icons.refresh_rounded, size: 20),
                color: AppTheme.stressOrange,
                tooltip: l10n.retry,
              ),
          ],
        ),
      ),
    );
  }
}
