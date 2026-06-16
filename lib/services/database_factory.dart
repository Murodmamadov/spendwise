import 'package:flutter/foundation.dart' show kIsWeb;
import 'IDatabaseService.dart';
import 'database_service.dart';
import 'database_service_web.dart';

IDatabaseService createDatabaseService() {
  if (kIsWeb) {
    return DatabaseServiceWeb();
  }
  return DatabaseService();
}
