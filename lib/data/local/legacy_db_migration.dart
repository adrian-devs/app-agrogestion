import 'dart:io';

import 'package:path_provider/path_provider.dart';
import '../../core/app_log.dart';

/// La base local se llamaba "guanasmart". Al renombrar la app a agrogestion,
/// el archivo se renombra una sola vez para no perder las mediciones guardadas.
Future<void> migrateLegacyDatabase() async {
  if (!Platform.isAndroid && !Platform.isIOS) return;
  try {
    final dir = await getApplicationDocumentsDirectory();
    final old = File('${dir.path}/guanasmart.sqlite');
    final current = File('${dir.path}/agrogestion.sqlite');
    if (!await old.exists() || await current.exists()) return;

    await old.rename(current.path);
    for (final suffix in ['-wal', '-shm', '-journal']) {
      final extra = File('${dir.path}/guanasmart.sqlite$suffix');
      if (await extra.exists()) {
        await extra.rename('${current.path}$suffix');
      }
    }
  } catch (e) {
    appLog('No se pudo migrar la base anterior', e);
  }
}
