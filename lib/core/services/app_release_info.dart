class AppReleaseInfo {
  final String version;
  final String releaseNotes;
  final String apkDownloadUrl;
  final DateTime publishedAt;
  final bool hasUpdate;

  AppReleaseInfo({
    required this.version,
    required this.releaseNotes,
    required this.apkDownloadUrl,
    required this.publishedAt,
    this.hasUpdate = false,
  });
}
