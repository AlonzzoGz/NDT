class Bodega {
  final int? id;
  final String nombre;
  final bool activa;

  Bodega({this.id, required this.nombre, this.activa = true});

  factory Bodega.fromMap(Map<String, dynamic> map) =>
      Bodega(id: map['id'], nombre: map['nombre'], activa: map['activa'] == 1);

  Map<String, dynamic> toMap() => {
    'id': id,
    'nombre': nombre,
    'activa': activa ? 1 : 0,
  };
}
