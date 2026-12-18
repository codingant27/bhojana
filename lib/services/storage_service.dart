import 'storage_interface.dart';
import 'storage_stub.dart' if (dart.library.html) 'storage_web.dart';

export 'storage_interface.dart';

Future<BhojanaStorage> initStorage() async {
  return await getStorageInstance();
}
