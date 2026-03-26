import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_gallery_saver/image_gallery_saver.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const MethodChannel channel = MethodChannel('image_gallery_saver');
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  final List<MethodCall> log = <MethodCall>[];
  bool? response;

  messenger.setMockMethodCallHandler(channel, (MethodCall methodCall) async {
    log.add(methodCall);
    return response;
  });

  tearDown(() {
    messenger.setMockMethodCallHandler(channel, null);
    log.clear();
  });

  test('saveImageToGallery test', () async {
    response = true;
    final Uint8List imageBytes = Uint8List(16);
    final bool? result = await ImageGallerySaver.saveImage(imageBytes);
    expect(
      log,
      <Matcher>[
        isMethodCall('saveImageToGallery', arguments: <String, dynamic>{
          'imageBytes': imageBytes,
          'quality': 80,
          'name': null,
          'isReturnImagePathOfIOS': false,
        })
      ],
    );
    expect(result, response);
  });
}
