import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'sync_client.dart';

final syncClientProvider = Provider<SyncClient>((ref) => SyncClient());
