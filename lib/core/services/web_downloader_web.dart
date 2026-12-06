import 'package:web/web.dart' as web;

/// Triggers a native browser file download using a temporary anchor element.
bool triggerBrowserFileDownload({
  required String url,
  required String fileName,
}) {
  final uri = Uri.tryParse(url);
  if (uri == null ||
      !uri.hasScheme ||
      (!uri.isScheme('https') && !uri.isScheme('http'))) {
    return false;
  }

  final body = web.document.body;
  if (body == null) {
    return false;
  }

  final anchor = web.document.createElement('a') as web.HTMLAnchorElement
    ..href = url
    ..download = fileName
    ..rel = 'noopener noreferrer'
    ..style.display = 'none';

  body.append(anchor);
  anchor.click();
  anchor.remove();
  return true;
}
