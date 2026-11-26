import 'package:flutter/foundation.dart';

const _printAccessToken = bool.fromEnvironment('DCC_DEBUG_PRINT_ACCESS_TOKEN');

void debugPrintDccAccessToken(Object? token) {
  if (kDebugMode && _printAccessToken && token is String && token.isNotEmpty) {
    const chunkSize = 440;
    final chunkCount = (token.length + chunkSize - 1) ~/ chunkSize;
    debugPrintSynchronously(
      'DCC_ACCESS_TOKEN: ${token.length} chars, $chunkCount parts',
    );
    for (var start = 0; start < token.length; start += chunkSize) {
      final end = start + chunkSize;
      final part = start ~/ chunkSize + 1;
      final chunk = token.substring(start, end < token.length ? end : null);
      debugPrintSynchronously('DCC_ACCESS_TOKEN [$part/$chunkCount]: $chunk');
    }
  }
}
