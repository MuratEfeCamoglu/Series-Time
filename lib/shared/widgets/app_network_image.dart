import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../theme/app_colors.dart';
import '../../theme/app_motion.dart';

/// Ağ görseli: kutunun ekrandaki boyutuna göre küçültülerek çözülür.
///
/// TMDB görselleri tam çözünürlükte çözülürse kaydırmada kare atlar ve bellek
/// şişer; bu yüzden tüm uzak görseller bu widget'tan geçer.
class AppNetworkImage extends StatelessWidget {
  const AppNetworkImage({
    super.key,
    required this.url,
    this.fit = BoxFit.cover,
    this.alignment = Alignment.center,
    this.fallback,
  });

  final String url;
  final BoxFit fit;
  final Alignment alignment;

  /// Yüklenirken ve hata olunca gösterilir; verilmezse düz yüzey rengi.
  final Widget? fallback;

  @override
  Widget build(BuildContext context) {
    final fallbackWidget = fallback ?? ColoredBox(color: AppColors.surfaceAlt);
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    final dpr = MediaQuery.devicePixelRatioOf(context);
    return LayoutBuilder(
      builder: (context, constraints) {
        return CachedNetworkImage(
          imageUrl: url,
          fit: fit,
          alignment: alignment,
          // Yalnızca genişlik verilir: iki kenar birden verilirse oran bozulur. Uzun
          // kenar kullanılır ki "cover" ile büyütülen görsel bulanıklaşmasın.
          memCacheWidth: _decodeWidth(constraints, dpr),
          fadeInDuration: reduceMotion ? Duration.zero : AppMotion.imageFade,
          fadeOutDuration: Duration.zero,
          placeholder: (_, _) => fallbackWidget,
          errorWidget: (_, _, _) => fallbackWidget,
        );
      },
    );
  }

  static int? _decodeWidth(BoxConstraints c, double dpr) {
    final w = c.hasBoundedWidth ? c.maxWidth : 0.0;
    final h = c.hasBoundedHeight ? c.maxHeight : 0.0;
    final side = math.max(w, h);
    if (side <= 0) return null;
    return (side * dpr).ceil();
  }
}
