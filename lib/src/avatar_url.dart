/// Whether an avatar loads [url]. On the web the browser also resolves `blob:`, `data:` and relative addresses.
bool isLoadableAvatarUrl(String url, {required bool web}) {
  final uri = Uri.tryParse(url);
  if (uri == null || url.isEmpty) return false;
  if (uri.isScheme('http') || uri.isScheme('https')) return uri.host.isNotEmpty;
  return web && (!uri.hasScheme || uri.isScheme('blob') || uri.isScheme('data'));
}
