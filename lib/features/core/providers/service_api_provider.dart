import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../services/process_service_api.dart';
import '../../../services/service_api.dart';

final serviceApiProvider = Provider<ServiceApi>((ref) {
  return ProcessServiceApi();
});
