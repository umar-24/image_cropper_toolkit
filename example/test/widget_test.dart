import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';

import 'package:example/main.dart';

void main() {
  testWidgets('shows cropper example home controls', (tester) async {
    tester.view.physicalSize = const Size(1200, 1800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(const CropperExampleApp());

    expect(find.text('Image Cropper Toolkit'), findsWidgets);
    expect(find.text('Pick image', skipOffstage: false), findsOneWidget);
    expect(find.text('Crop again', skipOffstage: false), findsOneWidget);
    expect(
      find.text('Pick an image to crop', skipOffstage: false),
      findsOneWidget,
    );
    expect(find.text('Example flow', skipOffstage: false), findsOneWidget);
  });
}
