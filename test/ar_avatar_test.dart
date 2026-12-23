import 'dart:async';

import 'package:arsenal/arsenal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'arsenal_test_helpers.dart';

void main() {
  setUpAll(loadArsenalFonts);

  testWidgets('ar_avatar initials golden', (tester) async {
    await pumpArsenalWidget(tester, const ArAvatar(initials: 'AB'));
    await expectLater(find.byType(ArAvatar), matchesGoldenFile('goldens/ar_avatar_initials.png'));
  });

  testWidgets('ar_avatar fallback golden', (tester) async {
    // No imageUrl and no initials → person icon fallback.
    await pumpArsenalWidget(tester, const ArAvatar());
    await expectLater(find.byType(ArAvatar), matchesGoldenFile('goldens/ar_avatar_fallback.png'));
  });

  for (final url in ['ftp://example.com/a.png', 'file:///etc/passwd', 'javascript:alert(1)', '', 'http://', '::bad']) {
    testWidgets('url "$url" falls back without building an Image', (tester) async {
      await pumpArsenalWidget(tester, ArAvatar(imageUrl: url, initials: 'ab'));
      expect(find.byType(Image), findsNothing);
      expect(find.text('AB'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('network images are decoded near display size', (tester) async {
    await pumpArsenalWidget(tester, const ArAvatar(imageUrl: 'https://example.com/huge.png', size: 40));
    final provider = tester.widget<Image>(find.byType(Image)).image;
    expect(provider, isA<ResizeImage>());
    final resize = provider as ResizeImage;
    // 40 logical px at devicePixelRatio 3, with at most 2x headroom.
    expect(resize.width, inInclusiveRange(120, 240));
    expect(resize.height, inInclusiveRange(120, 240));
  });

  testWidgets('shows the fallback while the image is loading', (tester) async {
    await pumpArsenalWidget(tester, ArAvatar(image: _TestImage(Completer<ImageInfo>().future), initials: 'ab'));
    expect(find.text('AB'), findsOneWidget);
  });

  testWidgets('falls back when the image fails to load', (tester) async {
    final load = Completer<ImageInfo>();
    await pumpArsenalWidget(tester, ArAvatar(image: _TestImage(load.future), initials: 'ab'));
    load.completeError(StateError('boom'));
    await tester.pumpAndSettle();
    expect(find.text('AB'), findsOneWidget);
    expect(find.byType(RawImage), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('initials and icon scale with size and ignore the user text scale', (tester) async {
    Future<double> initialsHeight(double size, double scale) async {
      await pumpArsenalWidget(
        tester,
        ArAvatar(initials: 'AB', size: size),
        textScale: scale,
      );
      return tester.getSize(find.text('AB')).height;
    }

    final small = await initialsHeight(48, 1);
    expect(await initialsHeight(96, 1), moreOrLessEquals(small * 2, epsilon: 2));
    expect(await initialsHeight(48, 3), small);

    await pumpArsenalWidget(tester, const ArAvatar(size: 96));
    expect(tester.widget<Icon>(find.byType(Icon)).size, greaterThan(30));
  });

  testWidgets('initials are at most three grapheme clusters', (tester) async {
    await pumpArsenalWidget(tester, const ArAvatar(initials: '👩‍🚀xyz'));
    expect(find.text('👩‍🚀XY'), findsOneWidget);
  });

  testWidgets('is an image with a label, or decorative without one', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpArsenalWidget(tester, const ArAvatar(initials: 'AB', semanticLabel: 'Alex Byrne'));
    expect(tester.getSemantics(find.byType(ArAvatar)), isSemantics(label: 'Alex Byrne', isImage: true));
    expect(find.bySemanticsLabel('AB'), findsNothing);

    await pumpArsenalWidget(tester, const ArAvatar());
    expect(find.semantics.byPredicate((node) => node.flagsCollection.isImage), findsNothing);
    handle.dispose();
  });

  testWidgets('a large avatar fits at 320px and 2.0 text scale', (tester) async {
    await pumpArsenalWidget(
      tester,
      const ArAvatar(initials: 'WW', size: 200),
      surface: const Size(320, 640),
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
  });

  testWidgets('three initials fit inside the ring', (tester) async {
    await pumpArsenalWidget(tester, const ArAvatar(initials: '+12', size: 32));
    final text = tester.getRect(find.text('+12'));
    final avatar = tester.getRect(find.byType(ArAvatar));
    expect(text.left, greaterThanOrEqualTo(avatar.left));
    expect(text.right, lessThanOrEqualTo(avatar.right));
  });
}

/// An image whose load the test controls.
class _TestImage extends ImageProvider<_TestImage> {
  _TestImage(this.result);

  final Future<ImageInfo> result;

  @override
  Future<_TestImage> obtainKey(ImageConfiguration configuration) => SynchronousFuture<_TestImage>(this);

  @override
  ImageStreamCompleter loadImage(_TestImage key, ImageDecoderCallback decode) => OneFrameImageStreamCompleter(result);
}
