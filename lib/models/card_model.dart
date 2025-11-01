// lib/models/card_model.dart

class CardModel {
  final String id;
  final String cardHolderName;
  final String cardNumber;
  final String expiryDate; // Sẽ lưu dưới dạng MM/YY

  CardModel({
    required this.id,
    required this.cardHolderName,
    required this.cardNumber,
    required this.expiryDate,
  });

  // Lấy 4 số cuối của thẻ
  String get last4Digits {
    if (cardNumber.length >= 4) {
      return cardNumber.substring(cardNumber.length - 4);
    }
    return '****';
  }

  // Lấy loại thẻ (Giả lập đơn giản)
  String get cardBrand {
    if (cardNumber.startsWith('4')) return 'Visa';
    if (cardNumber.startsWith('5')) return 'Mastercard';
    return 'Card'; // Mặc định
  }

  factory CardModel.fromMap(String id, Map<String, dynamic> data) {
    return CardModel(
      id: id,
      cardHolderName: data['cardHolderName'] ?? '',
      cardNumber: data['cardNumber'] ?? '',
      expiryDate: data['expiryDate'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'cardHolderName': cardHolderName,
      'cardNumber': cardNumber,
      'expiryDate': expiryDate,
    };
  }

  CardModel copyWith({
    String? id,
    String? cardHolderName,
    String? cardNumber,
    String? expiryDate,
  }) {
    return CardModel(
      id: id ?? this.id,
      cardHolderName: cardHolderName ?? this.cardHolderName,
      cardNumber: cardNumber ?? this.cardNumber,
      expiryDate: expiryDate ?? this.expiryDate,
    );
  }
}