class ServiceRequest {
  final int id;
  final String serviceType;
  final String originText;
  final String destText;

  ServiceRequest({
    required this.id,
    required this.serviceType,
    required this.originText,
    required this.destText,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) {
    return ServiceRequest(
      id: json['id'],
      serviceType: json['service_type'],
      originText: json['origin_text'],
      destText: json['dest_text'],
    );
  }
}
