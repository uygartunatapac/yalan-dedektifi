import 'dart:async';

import 'package:flutter/material.dart';

/// Daktilo efektiyle metni harf harf gösteren widget.
/// Gemini'dan gelen yanıtlar için gerilim hissi yaratır.
class TypewriterText extends StatefulWidget {
  final String text;
  final TextStyle? style;
  final Duration charDelay;
  final VoidCallback? onCompleted;

  const TypewriterText({
    super.key,
    required this.text,
    this.style,
    this.charDelay = const Duration(milliseconds: 30),
    this.onCompleted,
  });

  @override
  State<TypewriterText> createState() => _TypewriterTextState();
}

class _TypewriterTextState extends State<TypewriterText> {
  String _displayedText = '';
  Timer? _timer;
  int _currentIndex = 0;
  bool _isCompleted = false;

  @override
  void initState() {
    super.initState();
    _startTyping();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.of(context).disableAnimations && !_isCompleted) {
      _skipToEnd();
    }
  }

  @override
  void didUpdateWidget(covariant TypewriterText oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Yeni metin geldiğinde animasyonu sıfırla
    if (widget.text != oldWidget.text) {
      _reset();
      _startTyping();
    }
  }

  void _startTyping() {
    if (widget.text.isEmpty) {
      _isCompleted = true;
      widget.onCompleted?.call();
      return;
    }

    _timer = Timer.periodic(widget.charDelay, (timer) {
      if (!mounted) {
        timer.cancel();
        return;
      }
      if (_currentIndex < widget.text.length) {
        setState(() {
          _currentIndex++;
          _displayedText = widget.text.substring(0, _currentIndex);
        });
      } else {
        timer.cancel();
        _isCompleted = true;
        widget.onCompleted?.call();
      }
    });
  }

  void _reset() {
    _timer?.cancel();
    _currentIndex = 0;
    _displayedText = '';
    _isCompleted = false;
  }

  /// Dokunulduğunda animasyonu tamamla (sabırsız oyuncular için)
  void _skipToEnd() {
    if (_isCompleted) return;
    _timer?.cancel();
    setState(() {
      _displayedText = widget.text;
      _currentIndex = widget.text.length;
      _isCompleted = true;
    });
    widget.onCompleted?.call();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: _skipToEnd,
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: _displayedText,
              style: widget.style,
            ),
            // Yanıp sönen imleç efekti (yazım devam ederken)
            if (!_isCompleted)
              WidgetSpan(
                child: _BlinkingCursor(
                  color: widget.style?.color ?? Colors.grey.shade200,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Yanıp sönen imleç widget'ı — daktilo hissini güçlendirir
class _BlinkingCursor extends StatefulWidget {
  final Color color;

  const _BlinkingCursor({required this.color});

  @override
  State<_BlinkingCursor> createState() => _BlinkingCursorState();
}

class _BlinkingCursorState extends State<_BlinkingCursor>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return FadeTransition(
      opacity: _controller,
      child: Text(
        '▌',
        style: TextStyle(
          color: widget.color.withValues(alpha: 0.6),
          fontSize: 14,
          fontWeight: FontWeight.w300,
        ),
      ),
    );
  }
}
