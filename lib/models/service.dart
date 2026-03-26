class ShoeService {
  final String id;
  final String name;
  final String description;
  final double price;
  final int durationMinutes;
  final bool active;

  ShoeService({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.durationMinutes,
    required this.active,
  });

  factory ShoeService.fromJson(Map<String, dynamic> json) {
    return ShoeService(
      id: json['id'] ?? '',
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      price: (json['price'] ?? 0).toDouble(),
      durationMinutes: json['durationMinutes'] ?? 0,
      active: json['active'] ?? false,
    );
  }
}
