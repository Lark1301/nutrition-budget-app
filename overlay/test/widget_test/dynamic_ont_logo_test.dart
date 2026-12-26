import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:opennutritracker/core/presentation/widgets/dynamic_ont_logo.dart';

void main() {
  testWidgets('logo renders the ouroboros PNG, not the embedded-raster SVG',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(body: SizedBox(width: 40, child: DynamicOntLogo())),
      ),
    );

    // flutter_svg cannot render the base64 PNG embedded in
    // ont_logo_square.svg; it showed only the blue rect (plain blue
    // square on web, 2026-12-26). Lock the PNG path.
    expect(find.byType(SvgPicture), findsNothing);
    final image = tester.widget<Image>(find.byType(Image));
    expect(
      (image.image as AssetImage).assetName,
      'assets/icon/ont_logo_square_color_back_1024x1024.png',
    );
  });
}
