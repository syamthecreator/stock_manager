import 'dart:convert';
import 'dart:js_interop';
import 'dart:typed_data';

@JS('wsXlsxToCsv')
external JSString _wsXlsxToCsv(JSString base64Data);

Future<String> convertXlsxBytesToCsv(Uint8List bytes) async {
  final base64Str = base64Encode(bytes);
  return _wsXlsxToCsv(base64Str.toJS).toDart;
}
