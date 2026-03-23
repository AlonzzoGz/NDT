class ItemTraslado {
  final int? id;
  final int trasladoId;
  final int productoId;
  final int bodegaId;
  final int cantidadValor;
  final String cantidadTipo;
  final String prioridad;
  final String? notas;

  // Para mostrar en UI (joins)
  final String? productoNombre;
  final String? fabricante;
  final String? bodegaNombre;

  ItemTraslado({
    this.id,
    required this.trasladoId,
    required this.productoId,
    required this.bodegaId,
    required this.cantidadValor,
    this.cantidadTipo = 'UNIDAD',
    this.prioridad = 'ESTANDAR',
    this.notas,
    this.productoNombre,
    this.fabricante,
    this.bodegaNombre,
  });

  factory ItemTraslado.fromMap(Map<String, dynamic> map) => ItemTraslado(
    id: map['id'],
    trasladoId: map['traslado_id'],
    productoId: map['producto_id'],
    bodegaId: map['bodega_id'],
    cantidadValor: map['cantidad_valor'],
    cantidadTipo: map['cantidad_tipo'],
    prioridad: map['prioridad'],
    notas: map['notas'],
    productoNombre: map['producto_nombre'],
    fabricante: map['fabricante'],
    bodegaNombre: map['bodega_nombre'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'traslado_id': trasladoId,
    'producto_id': productoId,
    'bodega_id': bodegaId,
    'cantidad_valor': cantidadValor,
    'cantidad_tipo': cantidadTipo,
    'prioridad': prioridad,
    'notas': notas,
  };
}
