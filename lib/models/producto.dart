class Producto {
  final int? id;
  final String nombre;
  final String? fabricante;
  final bool activo;

  Producto({
    this.id,
    required this.nombre,
    this.fabricante,
    this.activo = true,
  });

  factory Producto.fromMap(Map<String, dynamic> map) => Producto(
    id: map['id'],
    nombre: map['nombre'],
    fabricante: map['fabricante'],
    activo: map['activo'] == 1,
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'nombre': nombre,
    'fabricante': fabricante,
    'activo': activo ? 1 : 0,
  };
}
