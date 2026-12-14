import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('wsExtractPdfText')
external JSPromise<JSString> _wsExtractPdfText(JSString base64Data);

Future<String> extractPdfTextFromBytes(Uint8List bytes) async {
  final base64Str = base64Encode(bytes);
  final jsResult = await _wsExtractPdfText(base64Str.toJS).toDart;
  return jsResult.toDart;
}
