import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

class SmartEventImage extends StatelessWidget {
  const SmartEventImage({
    super.key,
    required this.path,
    this.fit = BoxFit.cover,
    this.width,
    this.height,
    this.emptyText = 'ảnh chưa update',
    this.iconSize = 38,
    this.compact = false,
  });

  final String? path;
  final BoxFit fit;
  final double? width;
  final double? height;
  final String emptyText;
  final double iconSize;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final p = path?.trim();
    if (p == null || p.isEmpty) {
      return _fallback();
    }

    if (p.startsWith('http://') || p.startsWith('https://')) {
      return Image.network(
        p,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    if (p.startsWith('assets/')) {
      return Image.asset(
        p,
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    if (!kIsWeb) {
      return Image.file(
        File(p),
        width: width,
        height: height,
        fit: fit,
        errorBuilder: (_, __, ___) => _fallback(),
      );
    }

    return _fallback();
  }

  Widget _fallback() {
    return Container(
      width: width,
      height: height,
      color: Colors.grey.withValues(alpha: 0.14),
      child: Center(
        child: compact
            ? Icon(
                Icons.image_not_supported_outlined,
                size: 22,
                color: Colors.grey,
              )
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(
                    Icons.image_not_supported_outlined,
                    size: iconSize,
                    color: Colors.grey,
                  ),
                  const SizedBox(height: 6),
                  Text(
                    emptyText,
                    style: const TextStyle(
                      color: Colors.grey,
                      fontWeight: FontWeight.w600,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
      ),
    );
  }
}
