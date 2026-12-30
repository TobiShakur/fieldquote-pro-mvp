/// Validated external URL and safe browser window target.
final class ValidatedExternalLink {
  const ValidatedExternalLink({
    required this.uri,
    required this.target,
  });

  final String uri;
  final String target;
}

final RegExp _controlChars = RegExp(r'[\x00-\x1F\x7F]');

/// Validates external URLs against an explicit lowercase scheme allowlist.
///
/// Only `https://` (non-empty host, opened in `_blank`) and `mailto:`
/// (non-empty address path, opened in `_self`) are accepted. Control
/// characters, CRLF sequences, and all other schemes are rejected.
ValidatedExternalLink? validateExternalLinkUrl(String rawUrl) {
  final trimmed = rawUrl.trim();
  if (trimmed.isEmpty || _controlChars.hasMatch(trimmed)) {
    return null;
  }

  final uri = Uri.tryParse(trimmed);
  if (uri == null || !uri.hasScheme) {
    return null;
  }

  if (uri.scheme == 'https' && trimmed.startsWith('https://')) {
    if (uri.host.isEmpty) return null;
    return ValidatedExternalLink(uri: uri.toString(), target: '_blank');
  }

  if (uri.scheme == 'mailto' && trimmed.startsWith('mailto:')) {
    final address = uri.path.trim();
    if (address.isEmpty || !address.contains('@') || address.contains('?')) {
      return null;
    }
    return ValidatedExternalLink(uri: uri.toString(), target: '_self');
  }

  return null;
}
