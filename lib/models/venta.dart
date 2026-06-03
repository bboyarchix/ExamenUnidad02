class Venta {
  int? id;
  String fecha;
  double total;
  int clienteId;
  int productoId;
  String? clienteNombre;
  String? productoNombre;

  Venta({
    this.id,
    required this.fecha,
    required this.total,
    required this.clienteId,
    required this.productoId,
    this.clienteNombre,
    this.productoNombre,
  });

  // La API devuelve: {id, client:{id,name}, created_at, total, details:[{product:{id,name}}]}
  factory Venta.fromJson(Map<String, dynamic> json) {
    String? prodNombre;
    int prodId = 0;
    if (json['details'] != null && (json['details'] as List).isNotEmpty) {
      final det = json['details'][0];
      prodNombre = det['product'] != null ? det['product']['name'] : null;
      prodId = det['product'] != null ? det['product']['id'] : 0;
    }
    return Venta(
      id: json['id'],
      fecha: json['created_at'] != null
          ? json['created_at'].toString().substring(0, 10)
          : DateTime.now().toString().substring(0, 10),
      total: double.parse(json['total'].toString()),
      clienteId: json['client'] is Map ? json['client']['id'] : json['client'],
      productoId: prodId,
      clienteNombre: json['client'] is Map ? json['client']['name'] : null,
      productoNombre: prodNombre,
    );
  }

  Map<String, dynamic> toJson() => {
    'fecha': fecha,
    'total': total,
    'cliente_id': clienteId,
    'producto_id': productoId,
  };
}