import "package:flutter_dotenv/flutter_dotenv.dart";

class Env {
  static String get useUrl {
    final use = dotenv.env["USE_URL"] ?? "DEBUG";
    final key = "BASE_URL_${use.toUpperCase()}";
    final value = dotenv.env[key];
    if (value == null || value.isEmpty) {
      throw Exception("USE_URL is not defined in .env");
    }
    return value;
  }
}
