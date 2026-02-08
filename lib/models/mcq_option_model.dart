class MCQOption {
  final String id;
  final String text;
  final bool isCorrect;
  final String orderCode;
  final String status;

  MCQOption({
    required this.id,
    required this.text,
    required this.isCorrect,
    required this.orderCode,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'text': text,
        'isCorrect': isCorrect,
        'orderCode': orderCode,
        'status': status,
      };

  factory MCQOption.fromJson(Map<String, dynamic> json) => MCQOption(
        id: json['id'],
        text: json['text'],
        isCorrect: json['isCorrect'],
        orderCode: json['orderCode'],
        status: json['status'],
      );
}
