import 'package:equatable/equatable.dart';

class WaterIntake extends Equatable {
  final String id;
  final String userId;
  final int amountMl;
  final DateTime createdAt;

  const WaterIntake({
    required this.id,
    required this.userId,
    required this.amountMl,
    required this.createdAt,
  });

  factory WaterIntake.fromJson(Map<String, dynamic> json) => WaterIntake(
        id: json['id'] as String,
        userId: json['user_id'] as String,
        amountMl: json['amount_ml'] as int,
        createdAt: DateTime.parse(json['created_at'] as String),
      );

  Map<String, dynamic> toJson() => {
        'user_id': userId,
        'amount_ml': amountMl,
      };

  @override
  List<Object?> get props => [id, userId, amountMl, createdAt];
}
