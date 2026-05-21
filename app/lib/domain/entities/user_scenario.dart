import 'operating_inputs.dart';
import 'purchase_inputs.dart';

class UserScenario {
  const UserScenario({
    required this.id,
    required this.title,
    required this.variantId,
    required this.variantDisplayName,
    required this.purchase,
    required this.operating,
    required this.createdAt,
  });

  final String id;
  final String title;
  final String variantId;
  final String variantDisplayName;
  final PurchaseInputs purchase;
  final OperatingInputs operating;
  final DateTime createdAt;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'variantId': variantId,
        'variantDisplayName': variantDisplayName,
        'purchase': purchase.toJson(),
        'operating': operating.toJson(),
        'createdAt': createdAt.toIso8601String(),
      };

  factory UserScenario.fromJson(Map<String, dynamic> json) {
    return UserScenario(
      id: json['id'] as String,
      title: json['title'] as String,
      variantId: json['variantId'] as String,
      variantDisplayName: json['variantDisplayName'] as String,
      purchase: PurchaseInputs.fromJson(
        json['purchase'] as Map<String, dynamic>,
      ),
      operating: OperatingInputs.fromJson(
        json['operating'] as Map<String, dynamic>,
      ),
      createdAt: DateTime.parse(json['createdAt'] as String),
    );
  }
}
