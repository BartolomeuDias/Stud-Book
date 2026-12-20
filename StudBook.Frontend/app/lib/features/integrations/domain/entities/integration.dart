import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class StubCall extends Equatable {
  const StubCall({
    required this.demoMode,
    required this.service,
    required this.status,
    required this.message,
  });

  final bool demoMode;
  final String service;
  final String status;
  final String message;

  @override
  List<Object?> get props => [demoMode, service, status, message];
}

class DemoNotice extends Equatable {
  const DemoNotice({
    required this.id,
    required this.recipientEmail,
    required this.subject,
    required this.body,
    required this.createdAt,
    this.relatedEntity,
  });

  final int id;
  final String recipientEmail;
  final String subject;
  final String body;
  final String? relatedEntity;
  final String createdAt;

  @override
  List<Object?> get props => [id, recipientEmail, subject, body, relatedEntity, createdAt];
}

class StubLogEntry extends Equatable {
  const StubLogEntry({
    required this.id,
    required this.serviceKey,
    required this.createdAt,
    required this.requestSummary,
    required this.resultStatus,
    required this.resultDetail,
  });

  final int id;
  final String serviceKey;
  final String createdAt;
  final String requestSummary;
  final String resultStatus;
  final String resultDetail;

  @override
  List<Object?> get props => [
    id,
    serviceKey,
    createdAt,
    requestSummary,
    resultStatus,
    resultDetail,
  ];
}

class SampleCertificate extends Equatable {
  const SampleCertificate({required this.bytes, required this.filename});

  final Uint8List bytes;
  final String filename;

  @override
  List<Object?> get props => [filename, bytes];
}

class PaymentRequest extends Equatable {
  const PaymentRequest({
    required this.amount,
    required this.currency,
    required this.description,
    this.clientId,
  });

  final double amount;
  final String currency;
  final String description;
  final int? clientId;

  @override
  List<Object?> get props => [amount, currency, description, clientId];
}

class NotificationRequest extends Equatable {
  const NotificationRequest({
    required this.recipientEmail,
    required this.subject,
    required this.body,
  });

  final String recipientEmail;
  final String subject;
  final String body;

  @override
  List<Object?> get props => [recipientEmail, subject, body];
}

class BreedAssociationRequest extends Equatable {
  const BreedAssociationRequest({required this.action, this.horseId, this.registrationNumber});

  final int? horseId;
  final String? registrationNumber;
  final String action;

  @override
  List<Object?> get props => [horseId, registrationNumber, action];
}

class SemenDeliveryRequest extends Equatable {
  const SemenDeliveryRequest({required this.deliveryAddress, this.stallionId, this.contactPhone});

  final int? stallionId;
  final String deliveryAddress;
  final String? contactPhone;

  @override
  List<Object?> get props => [stallionId, deliveryAddress, contactPhone];
}
