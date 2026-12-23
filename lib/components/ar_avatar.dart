import 'package:arsenal/colors.dart';
import 'package:arsenal/motion.dart';
import 'package:arsenal/src/avatar_url.dart';
import 'package:arsenal/theme.dart';
import 'package:arsenal/typography.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

/// A circular avatar with an accent ring, falling back to initials and then a person icon.
class ArAvatar extends StatelessWidget {
  /// Creates an avatar. [image] wins over [imageUrl].
  const ArAvatar({
    super.key,
    this.imageUrl,
    this.initials,
    this.size = 48,
    this.image,
    this.semanticLabel,
    this.color,
    this.initialsColor,
  });

  /// Colour of the ring and the initials. Defaults to the theme accent.
  final Color? color;

  /// Colour of the initials when it differs from the ring. Defaults to [color].
  final Color? initialsColor;

  /// An `http` or `https` image address, or on the web also a `blob:`, `data:` or relative one. Anything else is
  /// ignored.
  final String? imageUrl;

  /// Shown when there is no image; at most three characters are used.
  final String? initials;

  /// Diameter in logical pixels.
  final double size;

  /// An image from any source, such as an asset or memory.
  final ImageProvider? image;

  /// Accessible name. Defaults to [initials]; with neither the avatar is treated as decorative.
  final String? semanticLabel;

  ImageProvider? _provider() {
    if (image != null) return image;
    final url = imageUrl?.trim();
    if (url == null || !isLoadableAvatarUrl(url, web: kIsWeb)) return null;
    return NetworkImage(url);
  }

  // Decodes near display size instead of the source resolution.
  ImageProvider _bounded(ImageProvider provider, double devicePixelRatio) {
    final edge = size * devicePixelRatio * 2;
    // ResizeImage cannot wrap another ResizeImage.
    if (provider is ResizeImage || !edge.isFinite || edge < 1) return provider;
    return ResizeImage(provider, width: edge.ceil(), height: edge.ceil(), policy: ResizeImagePolicy.fit);
  }

  @override
  Widget build(BuildContext context) {
    final ring = color ?? ArsenalTheme.of(context).accent;
    final fallback = _Fallback(initials: initials, size: size, color: initialsColor ?? ring);
    final provider = _provider();
    final duration = ArsenalMotion.resolve(context, ArsenalMotion.standard);

    final avatar = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: ring, width: 1.5),
        color: ArsenalColors.surface,
      ),
      child: ClipOval(
        child: provider == null
            ? fallback
            : Image(
                image: _bounded(provider, MediaQuery.devicePixelRatioOf(context)),
                width: size,
                height: size,
                fit: BoxFit.cover,
                excludeFromSemantics: true,
                frameBuilder: (context, child, frame, wasSynchronouslyLoaded) {
                  if (wasSynchronouslyLoaded) return child;
                  return Stack(
                    fit: StackFit.expand,
                    children: [
                      AnimatedOpacity(opacity: frame == null ? 1 : 0, duration: duration, child: fallback),
                      AnimatedOpacity(opacity: frame == null ? 0 : 1, duration: duration, child: child),
                    ],
                  );
                },
                errorBuilder: (_, _, _) => fallback,
              ),
      ),
    );

    final label = semanticLabel ?? initials;
    if (label == null) return ExcludeSemantics(child: avatar);
    return Semantics(container: true, image: true, label: label, excludeSemantics: true, child: avatar);
  }
}

class _Fallback extends StatelessWidget {
  const _Fallback({this.initials, required this.size, required this.color});

  final String? initials;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final text = initials?.trim().characters.take(3).toString().toUpperCase() ?? '';

    return Container(
      width: size,
      height: size,
      color: ArsenalColors.surface,
      alignment: Alignment.center,
      child: text.isEmpty
          ? Icon(Icons.person, color: ArsenalColors.muted, size: size * 0.42)
          : Padding(
              padding: EdgeInsets.symmetric(horizontal: size * 0.12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  text,
                  maxLines: 1,
                  // Sized from the avatar, which does not grow with the user's text scale.
                  textScaler: TextScaler.noScaling,
                  style: ArsenalTypography.labelEmphasis.copyWith(color: color, fontSize: size * 0.36),
                ),
              ),
            ),
    );
  }
}
