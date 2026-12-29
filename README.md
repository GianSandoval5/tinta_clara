<!-- mobile-factory:hero -->
<div align="center">

# ◐ Tinta Clara

### Prueba el contraste antes de entregar la interfaz.

[![Flutter CI](https://github.com/GianSandoval5/tinta_clara/actions/workflows/ci.yml/badge.svg?branch=main)](https://github.com/GianSandoval5/tinta_clara/actions/workflows/ci.yml)
[![Flutter](https://img.shields.io/badge/Flutter-3.50.3-5233B1?logo=flutter)](https://docs.flutter.dev/install/archive)
[![MobileLab](https://img.shields.io/badge/MobileLab-1.1.0-25203B)](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0)
[![MIT](https://img.shields.io/badge/Licencia-MIT-CAFF9D)](LICENSE)

[Recorrido](#recorrido) · [Capturas](#capturas) · [Instalación](#instalación) · [MobileLab](#mobilelab) · [Calidad](#calidad) · [Arquitectura](#arquitectura) · [Guía remota](docs/integracion.md)

<img src="docs/media/Tinta-Clara-1920x1080.jpg" alt="Ilustración de Tinta Clara con muestras de color y la ficha Noche de tinta" width="860">

</div>

## Recorrido

Un pie de foto gris sobre blanco parece legible en la pantalla de diseño. ¿Qué pasa si se usa como texto normal en la app? Tinta Clara permite comparar la tinta y el fondo, probar cambios y entregar al equipo una ficha con los valores elegidos.

1. En **Taller**, conserva `#777777` y `#FFFFFF`. El objetivo AA normal exige 4.5:1. La relación real es aproximadamente 4.478 y la app muestra 4.47:1.
2. Abre **Ajustes** y elige **Aplicar texto**. El gris pasa a `#767676` y el valor mostrado sube a 4.54:1. También puedes cambiar el fondo o invertir ambos colores.
3. Nombra la combinación y guárdala. **Muestras** permite filtrar las pendientes y volver a cargar los datos. Usa nombres sintéticos.
4. Abre una **Ficha** para consultar las cuatro combinaciones de nivel y tamaño, editar, copiar al portapapeles o eliminar con confirmación.
5. En **Guía** consulta las diferencias entre AA, AAA y texto grande.

El cálculo linealiza los canales sRGB y compara luminancias relativas con la fórmula de [WCAG 2.2](https://www.w3.org/TR/WCAG22/#dfn-contrast-ratio). El veredicto usa el valor completo. La pantalla trunca a dos decimales. Para proponer un cambio, recorre hasta 255 pasos hacia blanco y negro, manteniendo fijo el otro color. Si ninguna opción individual alcanza la meta, ofrece cambiar ambos. La búsqueda no garantiza la menor diferencia perceptual.

## Capturas

Renderizados reales a 412 × 880 puntos lógicos con Flutter Test, Roboto y datos sintéticos. La portada es una ilustración promocional. Las capturas se regeneran con `flutter test tool/captures.dart` desde la raíz, con `FLUTTER_ROOT` apuntando al SDK.

<p align="center">
<img width="23%" src="docs/media/taller.png" alt="Taller con contraste insuficiente">
<img width="23%" src="docs/media/ajustes.png" alt="Alternativas de texto y fondo">
<img width="23%" src="docs/media/muestras.png" alt="Biblioteca de combinaciones">
<img width="23%" src="docs/media/ficha.png" alt="Detalle de contraste AA y AAA">
</p>

## Instalación

Entorno comprobado en Linux con Flutter estable 3.50.3, Dart 3.14.3, Material UI 1.13.0, http 1.6.0, JDK 17, Android SDK 36 y MobileLab 1.1.0. La compilación Android utiliza Gradle 9.5.0 y AGP 9.3.1. Consulta las [versiones resueltas](pubspec.lock). Requiere Python 3 para integración y un emulador o dispositivo para la ejecución interactiva.

Instala [Flutter](https://docs.flutter.dev/install) y las herramientas de Android Studio. Abre una terminal en la carpeta donde guardas tus proyectos y clona el repositorio. Ejecuta los demás comandos en la raíz de `tinta_clara`, donde está [pubspec.yaml](pubspec.yaml).

```sh
git clone https://github.com/GianSandoval5/tinta_clara.git
cd tinta_clara
flutter doctor -v
flutter pub get
flutter devices
```

## MobileLab

[MobileLab](https://github.com/GianSandoval5/MobileLab) proporciona una [Data API SQLite](https://github.com/GianSandoval5/MobileLab/blob/master/docs/data-api.md) para desarrollo y CI. No requiere cuenta, Docker, nube ni SDK de eventos. El cálculo funciona sin red. La biblioteca lee y escribe por HTTP y necesita el proceso local activo. Si falla, muestra el error y permite reintentar sin sustituir la base por memoria.

Descarga el CLI para tu sistema desde [Releases 1.1.0](https://github.com/GianSandoval5/MobileLab/releases/tag/v1.1.0). Compara el SHA-256 con la entrada del binario en `SHA256SUMS`, dale permiso de ejecución en Unix y coloca el ejecutable con nombre `mobilelab` en tu PATH. En Linux x86-64 puedes usar lo siguiente.

```bash
(
  set -e
  cd "$(mktemp -d)"
  base=https://github.com/GianSandoval5/MobileLab/releases/download/v1.1.0
  curl -fsSL "$base/mobilelab-linux-amd64" -o mobilelab
  echo "263305e2a0168d01af3334b5a62029e85bf0b319c20d343b35f4b3573459f953  mobilelab" | sha256sum -c -
  mkdir -p "$HOME/.local/bin"
  install -m 755 mobilelab "$HOME/.local/bin/mobilelab"
)
export PATH="$HOME/.local/bin:$PATH"
mobilelab version
mobilelab start --headless
```

Ejecuta el CLI desde la raíz. Mantén esa terminal abierta. En otra terminal, desde el mismo proyecto, prueba la colección y ejecuta la app.

```sh
curl http://127.0.0.1:4566/api/swatches
flutter run -d emulator-5554
```

Sustituye el identificador de ejemplo por el de `flutter devices`.

| Destino | URL | Configuración |
|---|---|---|
| Android Emulator | `http://10.0.2.2:4566` | Predeterminada |
| Simulador iOS | `http://127.0.0.1:4566` | Predeterminada |
| Android físico por USB | `http://127.0.0.1:4566` | Ejecuta `adb reverse tcp:4566 tcp:4566` y usa el parámetro inferior |
| Dispositivo por LAN | `http://IP_DEL_EQUIPO:4566` | Cambia temporalmente `server.host` a la IP LAN, reinicia MobileLab y usa la misma IP en la app |

```sh
flutter run --dart-define=MOBILELAB_URL=http://127.0.0.1:4566
```

El APK debug incluido por separado usa la ruta predeterminada del emulador. Para un dispositivo físico recompila con la URL correspondiente. Solo usa una red privada de confianza. No expongas el puerto a Internet. Android permite HTTP en debug. Los sistemas móviles pueden solicitar permisos de red local. Nunca incluyas secretos en `--dart-define`.

### Contrato y persistencia

- [mobilelab.yaml](mobilelab.yaml) fija interfaz, puerto y autenticación desactivada. [mobilelab/data.yaml](mobilelab/data.yaml) define `swatches` y su [semilla](mobilelab/seeds/swatches.json).
- `GET /api/swatches` lista. `PUT /api/swatches/{id}` crea o reemplaza de forma idempotente. `DELETE /api/swatches/{id}` elimina y responde 204. Cada documento lleva `id`, `name`, `ink`, `paper`, `goal` y `large`. La relación se recalcula.
- El primer arranque crea `mobilelab/data.db`. Al reiniciar se conservan los cambios. Si una colección queda vacía, MobileLab puede sembrarla otra vez. Comprueba el estado con `mobilelab db status`. Evita `db reset` sobre tu espacio de trabajo porque borra los documentos.
- El historial interno, los archivos SQLite, las credenciales y `.state.json` quedan fuera de Git. No uses datos personales ni paletas confidenciales.

## Calidad

```sh
dart format --output=none --set-exit-if-changed lib test tool
flutter analyze
flutter test --coverage
MOBILELAB_BIN="$(command -v mobilelab)" python3 scripts/verify_mobilelab.py
flutter build apk --debug
```

[CI](.github/workflows/ci.yml) instala el CLI con checksum mediante [run_mobilelab_checks.py](scripts/run_mobilelab_checks.py). [La prueba real](scripts/verify_mobilelab.py) usa un directorio temporal y un puerto libre. El [adaptador Dart](tool/probe.dart) lee las semillas, crea y reemplaza una muestra, comprueba los cambios después de reiniciar y confirma la eliminación tras un segundo reinicio. Las pruebas de [dominio, HTTP y estado](test/unit) y de [widgets](test/studio_test.dart) son independientes del servicio. El APK se genera en `build/app/outputs/flutter-apk/app-debug.apk`. También puedes descargar `android-debug-apk` desde una [ejecución de CI aprobada](https://github.com/GianSandoval5/tinta_clara/actions/workflows/ci.yml).

## Arquitectura

| Carpeta o archivo | Responsabilidad |
|---|---|
| [lib/main.dart](lib/main.dart) | URL por plataforma e inyección de `http.Client` y repositorio |
| [domain](lib/features/contrast/domain) | Color, luminancia, sugerencias, muestra y contrato `SampleRepository` |
| [data](lib/features/contrast/data) | DTO, validación de JSON, HTTP y tiempo de espera |
| [presentation](lib/features/contrast/presentation) | Estado observable, navegación, formularios y fichas |

### Límites y próximos pasos

La herramienta compara pares de colores opacos. No evalúa imágenes, transparencia, dispositivos físicos ni la conformidad completa de una interfaz. El tamaño grande se selecciona manualmente. El sandbox carece de autenticación, sincronización y control de conflictos. No se verificaron iOS ni web. Para producción sigue la [guía de sustitución del repositorio](docs/integracion.md).

Próximas mejoras previstas son una matriz de contrastes entre muestras, importación de tokens de diseño y composición de colores con alfa.

## Conecta con Gian Sandoval

**Gian Sandoval — Arquitecto Mobile**  
[GitHub](https://github.com/GianSandoval5) · [LinkedIn](https://www.linkedin.com/in/giansandoval/) · [Web](https://giansandoval.com)

Si Tinta Clara te ayuda a elegir una combinación más legible, te invito a dejar una ⭐ en el repositorio.

Código original bajo [licencia MIT](LICENSE). Las dependencias mantienen sus [avisos de terceros](THIRD_PARTY_NOTICES.md). Consulta [contribuciones](CONTRIBUTING.md), [conducta](CODE_OF_CONDUCT.md), [seguridad](SECURITY.md) y [cambios](CHANGELOG.md).
