# NDT — Notas de Traslado

App Android para gestión de traslados de inventario entre bodegas. Funciona 100% offline, sin necesidad de servidor ni conexión a internet.

## Descripción

NDT digitaliza el proceso de traslados de inventario, reemplazando el flujo manual en Excel. Permite crear traslados, agregar productos con autocompletado, generar PDFs organizados por bodega y mantener un historial completo de actividad.

## Stack

- **Framework:** Flutter 3.29.3
- **Base de datos:** SQLite (sqflite)
- **Generación de PDF:** dart-pdf
- **Plataforma:** Android

## Funcionalidades

- Dashboard con traslado en curso y últimos 10 traslados
- Crear traslados con folio automático `TRX-AAAA-NNNN`
- Agregar productos con autocompletado de nombre, fabricante y bodega
- Asignación de prioridad por ítem (Estándar / Urgente)
- Notas opcionales por ítem
- Finalizar y cancelar traslados
- Generación de PDF organizado por bodega
- Compartir PDF por WhatsApp, Gmail, Drive, etc.
- Catálogo de bodegas (crear, editar, activar/desactivar, eliminar)
- Catálogo de productos (crear, editar, activar/desactivar, eliminar)
- Bitácora de actividad local
- Limpieza automática (conserva solo los últimos 10 traslados)

## Estructura del proyecto
```
lib/
├── database/
│   ├── database_helper.dart   ← SQLite, tablas, seed
│   └── sgt_dao.dart           ← Consultas
├── models/
│   ├── user.dart
│   ├── bodega.dart
│   ├── producto.dart
│   ├── traslado.dart
│   ├── item_traslado.dart
│   ├── bitacora.dart
│   └── session.dart
├── screens/
│   ├── dashboard/
│   ├── traslados/
│   ├── bodegas/
│   ├── productos/
│   └── bitacora/
└── main.dart
```

## Instalación

### Requisitos
- Flutter 3.29.3 o superior
- Android SDK 35
- Java 17

### Pasos
```bash
git clone https://github.com/AlonzzoGz/NDT.git
cd NDT
flutter pub get
flutter run
```

### Generar APK
```bash
flutter build apk --release
```

El APK se genera en `build/app/outputs/flutter-apk/app-release.apk`

## Versiones

| Versión | Descripción |
|---------|-------------|
| v1.1.4  | Cuarta versión estable — app Android completa |



## Licencia

Uso interno — Confidencial.
