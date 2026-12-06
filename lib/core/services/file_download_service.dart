import 'web_downloader.dart' as web_downloader;

/// Contract for triggering a browser APK file download.
abstract interface class FileDownloadService {
  bool downloadFile({
    required String url,
    required String fileName,
  });
}

/// Web implementation that delegates to the conditional browser downloader.
final class WebFileDownloadService implements FileDownloadService {
  const WebFileDownloadService();

  @override
  bool downloadFile({
    required String url,
    required String fileName,
  }) {
    return web_downloader.triggerBrowserFileDownload(
      url: url,
      fileName: fileName,
    );
  }
}
