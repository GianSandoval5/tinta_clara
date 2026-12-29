# Contribuir a Tinta Clara

Describe el caso con dos colores HEX artificiales, el tamaño, la meta WCAG, la relación esperada y la plataforma. Para una propuesta de interfaz, explica cómo se usaría con lector de pantalla y texto ampliado. Abre una rama corta y acompaña cada corrección con una prueba de regresión.

```sh
flutter pub get
dart format lib test tool
flutter analyze
flutter test --coverage
python3 scripts/verify_mobilelab.py
flutter build apk --debug
```

Usa MobileLab 1.1.0 en PATH o define MOBILELAB_BIN. La verificación usa una carpeta temporal. Para cambios visuales ejecuta también `flutter test tool/captures.dart` y revisa las cuatro imágenes. No agregues información de clientes, ficheros generados de SQLite ni credenciales.

Presenta el cambio con la [plantilla](.github/pull_request_template.md). Contacto para coordinación profesional mediante [LinkedIn de Gian Sandoval](https://www.linkedin.com/in/giansandoval/).
