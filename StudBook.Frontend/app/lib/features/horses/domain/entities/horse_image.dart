import 'dart:typed_data';

import 'package:equatable/equatable.dart';

class HorseImage extends Equatable {
  const HorseImage({required this.bytes, required this.filename, required this.contentType});

  final Uint8List bytes;
  final String filename;
  final String contentType;

  @override
  List<Object?> get props => [filename, contentType, bytes];
}
