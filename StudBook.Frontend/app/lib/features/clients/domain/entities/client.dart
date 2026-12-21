import 'package:equatable/equatable.dart';

enum ClientType { stable, privateOwner }

class Client extends Equatable {
  const Client({required this.id, required this.name, required this.type, this.userId});

  final int id;
  final String name;
  final ClientType type;
  final int? userId;

  @override
  List<Object?> get props => [id, name, type, userId];
}
