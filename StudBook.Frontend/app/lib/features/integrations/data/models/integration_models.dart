import 'dart:typed_data';

import '../../../../core/network/api_config.dart';
import '../../domain/entities/integration.dart';

abstract final class IntegrationModels {
  static StubCall callFromJson(Map<String, dynamic> json) => StubCall(
    demoMode: json['demoMode'] as bool? ?? false,
    service: json['service'] as String? ?? '',
    status: json['status'] as String? ?? '',
    message: json['message'] as String? ?? '',
  );

  static DemoNotice noticeFromJson(Map<String, dynamic> json) => DemoNotice(
    id: json['id'] as int,
    recipientEmail: json['recipientEmail'] as String? ?? '',
    subject: json['subject'] as String? ?? '',
    body: json['body'] as String? ?? '',
    relatedEntity: json['relatedEntity'] as String?,
    createdAt: json['createdAt'] as String? ?? '',
  );

  static StubLogEntry logFromJson(Map<String, dynamic> json) => StubLogEntry(
    id: json['id'] as int,
    serviceKey: json['serviceKey'] as String? ?? '',
    createdAt: json['createdAt'] as String? ?? '',
    requestSummary: json['requestSummary'] as String? ?? '',
    resultStatus: json['resultStatus'] as String? ?? '',
    resultDetail: json['resultDetail'] as String? ?? '',
  );

  static List<DemoNotice> noticesFromJson(Map<String, dynamic> json) => [
    for (final item in json['items'] as List<dynamic>? ?? const [])
      noticeFromJson(item as Map<String, dynamic>),
  ];

  static List<StubLogEntry> logListFromJson(Map<String, dynamic> json) => [
    for (final item in json['items'] as List<dynamic>? ?? const [])
      logFromJson(item as Map<String, dynamic>),
  ];

  static Map<String, dynamic> paymentToJson(PaymentRequest request) => {
    'amount': request.amount,
    'currency': request.currency.trim(),
    'description': request.description.trim(),
    'clientId': request.clientId,
  };

  static Map<String, dynamic> notificationToJson(NotificationRequest request) => {
    'recipientEmail': request.recipientEmail.trim(),
    'subject': request.subject.trim(),
    'body': request.body.trim(),
  };

  static Map<String, dynamic> breedToJson(BreedAssociationRequest request) {
    final registration = request.registrationNumber?.trim();
    return {
      'horseId': request.horseId,
      'registrationNumber': registration == null || registration.isEmpty ? null : registration,
      'action': request.action.trim(),
    };
  }

  static Map<String, dynamic> semenToJson(SemenDeliveryRequest request) {
    final phone = request.contactPhone?.trim();
    return {
      'stallionId': request.stallionId,
      'deliveryAddress': request.deliveryAddress.trim(),
      'contactPhone': phone == null || phone.isEmpty ? null : phone,
    };
  }

  static SampleCertificate certificate(List<int> bytes) => SampleCertificate(
    bytes: bytes is Uint8List ? bytes : Uint8List.fromList(bytes),
    filename: ApiPaths.certificateSampleFilename,
  );
}
