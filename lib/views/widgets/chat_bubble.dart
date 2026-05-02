import 'package:flutter/material.dart';

import '../../core/constants/app_theme.dart';
import '../../l10n/app_localizations.dart';
import 'typewriter_text.dart';

class ChatBubble extends StatelessWidget {
  final String message;
  final bool isUser;
  final VoidCallback? onLongPress;

  /// true ise daktilo efektiyle gösterir (yeni şüpheli mesajları için)
  final bool useTypewriter;

  /// Daktilo animasyonu bittiğinde çağrılır
  final VoidCallback? onTypewriterCompleted;

  /// AI içeriği raporlama — sadece şüpheli mesajları için
  final VoidCallback? onReport;

  /// null = unchecked, 'lie' = caught lie, 'truth' = verified truth
  final String? checkStatus;

  const ChatBubble({
    super.key,
    required this.message,
    required this.isUser,
    this.onLongPress,
    this.useTypewriter = false,
    this.onTypewriterCompleted,
    this.onReport,
    this.checkStatus,
  });

  @override
  Widget build(BuildContext context) {
    final roleLabel = isUser
        ? AppLocalizations.of(context).detective
        : AppLocalizations.of(context).suspect;

    return Semantics(
      label: '$roleLabel: $message',
      button: !isUser && onLongPress != null,
      child: Align(
        alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
        child: GestureDetector(
          onLongPress: onLongPress,
          child: Container(
          constraints: BoxConstraints(
            maxWidth: MediaQuery.of(context).size.width * 0.78,
          ),
          margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 12),
          padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 14),
          decoration: BoxDecoration(
            gradient: isUser
                ? const LinearGradient(
                    colors: [AppTheme.policeBlue, AppTheme.policeBlueDark],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  )
                : const LinearGradient(
                    colors: [Color(0xFF1C2333), Color(0xFF21283B)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
            borderRadius: BorderRadius.only(
              topLeft: const Radius.circular(16),
              topRight: const Radius.circular(16),
              bottomLeft: isUser
                  ? const Radius.circular(16)
                  : const Radius.circular(4),
              bottomRight: isUser
                  ? const Radius.circular(4)
                  : const Radius.circular(16),
            ),
            border: Border.all(
              color: checkStatus == 'lie'
                  ? AppTheme.warningRed.withValues(alpha: 0.7)
                  : checkStatus == 'truth'
                      ? AppTheme.successGreen.withValues(alpha: 0.5)
                      : isUser
                          ? Colors.transparent
                          : const Color(0xFF2D333B),
              width: checkStatus != null ? 1.5 : 1,
            ),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.25),
                blurRadius: 6,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment:
                isUser ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isUser
                        ? AppLocalizations.of(context).detective
                        : AppLocalizations.of(context).suspect,
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: isUser
                          ? Colors.white.withValues(alpha: 0.7)
                          : const Color(0xFF8B949E),
                    ),
                  ),
                  if (!isUser) ...[
                    const SizedBox(width: 6),
                    Icon(
                      Icons.touch_app_rounded,
                      size: 11,
                      color: Colors.grey.shade700,
                    ),
                  ],
                  if (!isUser && onReport != null) ...[
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: onReport,
                      child: Icon(
                        Icons.flag_outlined,
                        size: 13,
                        color: Colors.grey.shade700,
                      ),
                    ),
                  ],
                  if (checkStatus != null) ...[
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 1),
                      decoration: BoxDecoration(
                        color: checkStatus == 'lie'
                            ? AppTheme.warningRed.withValues(alpha: 0.2)
                            : AppTheme.successGreen.withValues(alpha: 0.15),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        checkStatus == 'lie'
                            ? AppLocalizations.of(context).lieMarker
                            : AppLocalizations.of(context).truthMarker,
                        style: TextStyle(
                          fontSize: 9,
                          fontWeight: FontWeight.w800,
                          color: checkStatus == 'lie'
                              ? AppTheme.warningRed
                              : AppTheme.successGreen,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 4),
              if (useTypewriter && !isUser)
                TypewriterText(
                  text: message,
                  style: TextStyle(
                    fontSize: 15,
                    color: Colors.grey.shade200,
                    height: 1.4,
                  ),
                  onCompleted: onTypewriterCompleted,
                )
              else
                Text(
                  message,
                  style: TextStyle(
                    fontSize: 15,
                    color: isUser ? Colors.white : Colors.grey.shade200,
                    height: 1.4,
                  ),
                ),
            ],
          ),
        ),
        ),
      ),
    );
  }
}
