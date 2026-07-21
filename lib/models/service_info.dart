class ServiceInfo {
  final String serviceName;
  final String provider;

  ServiceInfo({required this.serviceName, required this.provider});

  factory ServiceInfo.fromJson(Map<String, dynamic> json) {
    return ServiceInfo(
      serviceName: (json['serviceName'] as String?) ?? '',
      provider: (json['provider'] as String?) ?? '',
    );
  }
}
