class Proveedor {
  int? id;
  String nombre;
  String ruc;
  String telefono;
  int isPending;

  Proveedor({
    this.id,
    required this.nombre,
    required this.ruc,
    required this.telefono,
    this.isPending = 0,
  });


  factory Proveedor.fromJson(Map<String, dynamic> json) => Proveedor(
    id: json['id'],
    nombre: json['nombre'],
    ruc: json['ruc'],
    telefono: json['telefono'],
    isPending: 0,
  );


  Map<String, dynamic> toJson() => {
    if (id != null) 'id': id,
    'nombre': nombre,
    'ruc': ruc,
    'telefono': telefono,
  };


  factory Proveedor.fromMap(Map<String, dynamic> map) => Proveedor(
    id: map['id'],
    nombre: map['nombre'],
    ruc: map['ruc'],
    telefono: map['telefono'],
    isPending: map['isPending'] ?? 0,
  );


  Map<String, dynamic> toMap() => {
    'id': id,
    'nombre': nombre,
    'ruc': ruc,
    'telefono': telefono,
    'isPending': isPending,
  };
}