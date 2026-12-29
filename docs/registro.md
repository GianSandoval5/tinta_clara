# Registro del 17 de diciembre de 2026 · Lima

Tinta Clara · Flutter · accesibilidad visual para equipos de producto · colección `/api/swatches`. Caso distintivo para evitar duplicados en próximas entregas: evaluar una pareja HEX, comparar el cambio de tinta y el de papel, guardar una decisión y copiar su ficha. Se revisaron las entregas anteriores, incluida Casa en Capas, que mantiene su solicitud separada.

## Referencias consultadas

- [Criterio AA](https://www.w3.org/WAI/WCAG22/Understanding/contrast-minimum.html), [criterio AAA](https://www.w3.org/WAI/WCAG22/Understanding/contrast-enhanced.html) y [luminancia](https://www.w3.org/TR/WCAG22/#dfn-relative-luminance) de W3C.
- [Accesibilidad en Flutter](https://docs.flutter.dev/ui/accessibility/accessibility-testing), [archivo del SDK](https://docs.flutter.dev/install/archive) y [Material UI](https://github.com/flutter/packages/tree/main/packages/material_ui).
- [BBC Color Contrast Checker](https://github.com/bbc/color-contrast-checker) como referencia del problema. Implementación propia de cálculo y ajustes en Dart, sin código ni recursos de ese proyecto.
- [MobileLab](https://github.com/GianSandoval5/MobileLab/blob/master/docs/data-api.md) para la persistencia local.

## Verificación local

Flutter 3.50.3, Dart 3.14.3, JDK 17. Formato y análisis correctos. Pasaron 16 pruebas y el informe LCOV registró 436 de 454 líneas cubiertas. La verificación HTTP real comprobó creación, reemplazo y borrado después de dos reinicios. OSV revisó 31 paquetes alojados sin hallazgos. El APK debug se compiló para SDK 36 y se comprobó la firma con apksigner. Las cuatro imágenes de interfaz proceden de Flutter Test. No se probó un dispositivo físico ni una compilación iOS. La publicación requiere superar los controles remotos.
