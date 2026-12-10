import 'package:http/http.dart' as http;

/// The one place an [http.Client] is created, so that package:http stays
/// inside core/api and *_repository.dart files (R10) — main.dart calls this
/// instead of importing package:http itself. Tests pass a MockClient
/// straight to ApiClient.
http.Client createHttpClient() => http.Client();
