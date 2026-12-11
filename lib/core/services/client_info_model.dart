class ClientInfo {
  final String browser;
  final String os;
  final String screen;
  final String userAgent;

  const ClientInfo({
    this.browser = '',
    this.os = '',
    this.screen = '',
    this.userAgent = '',
  });

  String get device {
    final parts = [browser, os].where((part) => part.isNotEmpty).toList();
    return parts.join(' · ');
  }
}
