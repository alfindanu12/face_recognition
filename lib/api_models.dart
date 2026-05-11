class UserModel {
  final int id;
  final String name;
  final String email;
  final String createdAt;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.createdAt,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as int,
        name: json['name'] as String,
        email: json['email'] as String,
        createdAt: json['created_at'] as String,
      );
}

class RegisterResponse {
  final String status;
  final String message;
  final int userId;
  final String name;

  const RegisterResponse({
    required this.status,
    required this.message,
    required this.userId,
    required this.name,
  });

  factory RegisterResponse.fromJson(Map<String, dynamic> json) =>
      RegisterResponse(
        status: json['status'] as String,
        message: json['message'] as String,
        userId: json['user_id'] as int,
        name: json['name'] as String,
      );
}

class RecognizeResponse {
  final String status;
  final bool recognized;
  final int? userId;
  final String? name;
  final String? email;
  final double? confidence;
  final String message;

  const RecognizeResponse({
    required this.status,
    required this.recognized,
    this.userId,
    this.name,
    this.email,
    this.confidence,
    required this.message,
  });

  factory RecognizeResponse.fromJson(Map<String, dynamic> json) =>
      RecognizeResponse(
        status: json['status'] as String,
        recognized: json['recognized'] as bool,
        userId: json['user_id'] as int?,
        name: json['name'] as String?,
        email: json['email'] as String?,
        confidence: (json['confidence'] as num?)?.toDouble(),
        message: json['message'] as String,
      );

  /// Confidence as percentage string, e.g. "91.2%"
  String get confidencePercent =>
      confidence != null ? '${(confidence! * 100).toStringAsFixed(1)}%' : '–';
}
