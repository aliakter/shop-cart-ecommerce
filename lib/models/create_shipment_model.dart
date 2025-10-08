class CreateShipmentModel {
  final String id;
  final String title;
  final int qty;
  final String imageUrl;
  bool selected;

  CreateShipmentModel({
    required this.id,
    required this.title,
    required this.qty,
    required this.imageUrl,
    this.selected = false,
  });

  CreateShipmentModel copyWith({bool? selected}) {
    return CreateShipmentModel(
      id: id,
      title: title,
      qty: qty,
      imageUrl: imageUrl,
      selected: selected ?? this.selected,
    );
  }
}
