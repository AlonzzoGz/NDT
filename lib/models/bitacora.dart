class Bitacora {
  final int? id;
  final int userId;
  final String accion;
  final String descripcion;
  final String createdAt;

  // Para mostrar en UI
  final String? userName;

  Bitacora({
    this.id,
    required this.userId,
    required this.accion,
    required this.descripcion,
    required this.createdAt,
    this.userName,
  });

  factory Bitacora.fromMap(Map<String, dynamic> map) => Bitacora(
    id: map['id'],
    userId: map['user_id'],
    accion: map['accion'],
    descripcion: map['descripcion'],
    createdAt: map['created_at'],
    userName: map['user_name'],
  );

  Map<String, dynamic> toMap() => {
    'id': id,
    'user_id': userId,
    'accion': accion,
    'descripcion': descripcion,
    'created_at': createdAt,
  };
}
