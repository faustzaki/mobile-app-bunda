import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:ota_update/ota_update.dart';
import 'app_release_info.dart';

class UpdateService {
  static const String _repoName = 'faustzaki/mobile-app-bunda';
  static const String _apiUrl = 'https://api.github.com/repos/$_repoName/releases/latest';

  static Future<AppReleaseInfo?> checkUpdate() async {
    try {
      final response = await http.get(Uri.parse(_apiUrl)).timeout(const Duration(seconds: 10));
      
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        
        final String tagName = data['tag_name'] ?? '';
        final serverVersion = tagName.replaceAll('v', '').split('+')[0]; 
        
        final String body = data['body'] ?? 'Pembaruan aplikasi tersedia.';
        final String publishedAt = data['published_at'] ?? '';
        
        String apkUrl = '';
        if (data['assets'] != null && data['assets'] is List) {
          for (var asset in data['assets']) {
            if (asset['name'] != null && asset['name'].toString().endsWith('.apk')) {
              apkUrl = asset['browser_download_url'];
              break;
            }
          }
        }
        
        if (apkUrl.isEmpty) {
          return null; 
        }
        
        final packageInfo = await PackageInfo.fromPlatform();
        final localVersion = packageInfo.version.split('+')[0];
        
        final hasUpdate = _isVersionGreater(serverVersion, localVersion);
        
        return AppReleaseInfo(
          version: tagName,
          releaseNotes: body,
          apkDownloadUrl: apkUrl,
          publishedAt: DateTime.tryParse(publishedAt) ?? DateTime.now(),
          hasUpdate: hasUpdate,
        );
      }
      return null;
    } catch (e) {
      return null;
    }
  }
  
  static bool _isVersionGreater(String serverVersion, String localVersion) {
    try {
      List<int> sParts = serverVersion.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      List<int> lParts = localVersion.split('.').map((e) => int.tryParse(e) ?? 0).toList();
      
      for (int i = 0; i < 3; i++) {
        int s = i < sParts.length ? sParts[i] : 0;
        int l = i < lParts.length ? lParts[i] : 0;
        
        if (s > l) return true;
        if (s < l) return false;
      }
      return false;
    } catch (_) {
      return false;
    }
  }
  
  static Future<String> resolveDirectUrl(String url) async {
    try {
      final client = http.Client();
      final request = http.Request('GET', Uri.parse(url))..followRedirects = false;
      final response = await client.send(request);
      if (response.statusCode == 302 || response.statusCode == 301 || response.statusCode == 307 || response.statusCode == 308) {
        final redirectUrl = response.headers['location'];
        if (redirectUrl != null && redirectUrl.isNotEmpty) {
          return redirectUrl;
        }
      }
    } catch (_) {}
    return url;
  }

  static Stream<OtaEvent> downloadAndInstallUpdate(String downloadUrl) async* {
    final directUrl = await resolveDirectUrl(downloadUrl);
    yield* OtaUpdate().execute(
      directUrl,
      destinationFilename: 'bunda_update.apk',
    );
  }
}
