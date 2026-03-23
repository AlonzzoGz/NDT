class Traslado {
  final int? id;
  final String folio;
  final int userId;
  final String estado;
  final String iniciadoEn;
  final String? finalizadoEn;

  Traslado({
    this.id,
    required this.folio,
    required this.userId,
    this.estado = 'ABIERTO',
    required this.iniciadoEn,
    this.finalizadoEn,
  });

  factory Traslado.fromMap(Map<String, dynamic> map) => Traslado(
    id: map['id'],
    folio: map['folio'],
    userId: map['user_id'],
    estado: map['estado'],
    iniciadoEn: map['iniciado_en'],
    finalizadoEn: map['finalizado_en'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'folio': folio,
    'user_id': userId,
    'estado': estado,
    'iniciado_en': iniciadoEn,
    'finalizado_en': finalizadoEn,
  };
}
