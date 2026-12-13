class ServerConfig {
  const ServerConfig({
    this.url = 'https://pwincess.tail805941.ts.net',
    this.token = '',
    this.model = 'gemma4:e2b',
  });
  final String url, token, model;
  String? get problem {
    final uri = Uri.tryParse(url);
    if (uri == null ||
        uri.scheme != 'https' ||
        uri.host.isEmpty ||
        uri.userInfo.isNotEmpty ||
        uri.hasQuery ||
        uri.hasFragment ||
        RegExp(r'[\s\\@]').hasMatch(url) ||
        uri.port > 65535 ||
        uri.port == 0) {
      return 'Enter a valid HTTPS service URL without credentials, query or fragment.';
    }
    if (!RegExp(r'^[!-~]+$').hasMatch(token)) {
      return 'Enter an API token without spaces in Server Settings.';
    }
    if (model.isEmpty) return 'Enter a model name in Server Settings.';
    return null;
  }
}
