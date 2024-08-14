class SipInfo {
  String proxy;
  String domain;
  String port;
  String extension;
  String password;

  SipInfo({
    required this.proxy,
    required this.domain,
    required this.port,
    required this.extension,
    required this.password,
  });

  @override
  String toString() {
    return 'SipInfo{proxy: $proxy, domain: $domain, port: $port, extension: $extension, password: $password}';
  }
}
