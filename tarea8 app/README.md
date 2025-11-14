# Tarea 8 - Map example (Flutter)

Pequeña aplicación Flutter que muestra:

- Pantalla de entrada: nombre, apellido, latitud y longitud.
- Al presionar "Siguiente" muestra un mapa con un marcador en las coordenadas indicadas.
- Al hacer clic en el marcador se realiza geocodificación inversa (Nominatim) y se muestra el nombre, apellido y la ciudad/país del marcador.

Requisitos
- Flutter SDK instalado (https://flutter.dev)
- Conexión a Internet (para los tiles de OpenStreetMap y la API de Nominatim)

Cómo ejecutar

1. Abrir PowerShell en la carpeta del proyecto (donde está `pubspec.yaml`).
2. Obtener dependencias:

```powershell
flutter pub get
```

3. Ejecutar en un emulador o dispositivo conectado:

```powershell
flutter run
```

Consideraciones
- La geocodificación inversa usa el servicio público de Nominatim (OpenStreetMap). Respete sus límites de uso y agregue su propia instancia o clave si la app va a tener mucho tráfico.
- Si prefiere Google Maps, cambie a `google_maps_flutter` y configure las API keys apropiadas.

Archivos principales
- `lib/main.dart` – contiene la UI de entrada y la pantalla de mapa.
- `pubspec.yaml` – dependencias necesarias.

Notas finales
- No ejecuté build/test en este entorno; por favor ejecute `flutter pub get` y `flutter run` en su máquina para probar. Si aparecen errores de versión, ajuste las versiones de las dependencias en `pubspec.yaml` según su SDK Flutter.
