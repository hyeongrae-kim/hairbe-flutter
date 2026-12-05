import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';

final httpClientProvider = Provider((ref) {
  return HttpClient();
});