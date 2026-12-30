import 'package:web/web.dart' as web;

import 'external_link_validator.dart';

/// Opens an allowlisted external link (`https` or `mailto`) via `package:web`.
bool openExternalLink(String url) {
  final validated = validateExternalLinkUrl(url);
  if (validated == null) {
    return false;
  }
  return web.window.open(
        validated.uri,
        validated.target,
        'noopener,noreferrer',
      ) !=
      null;
}
