import 'package:pocketbase/pocketbase.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Holds the shared PocketBase client. Each server keeps its own saved login,
/// so people stay signed in between launches and when switching houses.
class PocketBaseService {
  PocketBaseService._internal();
  static final PocketBaseService _instance = PocketBaseService._internal();
  factory PocketBaseService() => _instance;

  SharedPreferences? _prefs;

  late PocketBase client;

  /// Loads the storage used for saved logins. Call once before [init].
  Future<void> loadStorage() async {
    _prefs = await SharedPreferences.getInstance();
  }

  void init(String baseUrl) => client = _createClient(baseUrl);

  /// Points the app at another server. Keeps the current client, and with it
  /// the session, when the URL did not change.
  void setBaseUrl(String baseUrl) {
    if (client.baseURL == baseUrl) return;
    client = _createClient(baseUrl);
  }

  PocketBase _createClient(String baseUrl) {
    final prefs = _prefs;
    if (prefs == null) return PocketBase(baseUrl);

    final key = 'pb_auth:$baseUrl';
    return PocketBase(
      baseUrl,
      authStore: AsyncAuthStore(
        initial: prefs.getString(key),
        save: (data) async => prefs.setString(key, data),
        clear: () async => prefs.remove(key),
      ),
    );
  }

  Future<String>? _fileToken;
  DateTime _fileTokenExpires = DateTime(0);
  PocketBase? _fileTokenClient;

  /// Photos are private: viewing one needs a short-lived token.
  Future<String> fileToken() {
    final now = DateTime.now();
    if (_fileToken == null ||
        now.isAfter(_fileTokenExpires) ||
        !identical(_fileTokenClient, client)) {
      _fileTokenClient = client;
      // Tokens are valid for three minutes.
      _fileTokenExpires = now.add(const Duration(minutes: 2));
      final token = client.files.getToken();
      _fileToken = token;
      token.ignore();
      token.onError((_, _) {
        _fileToken = null;
        return '';
      }).ignore();
    }
    return _fileToken!;
  }

  /// Builds the URL for a file stored in PocketBase.
  String fileUrl(String collectionId, String recordId, String filename) {
    return '${client.baseURL}/api/files/$collectionId/$recordId/$filename';
  }
}
