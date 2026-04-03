import "package:body_switch_flutter_trainer/core/storage/token_storage.dart";
import "dio_client.dart";

final tokenStorage = TokenStorage();
final dio = DioClient(tokenStorage).create();
