part of 'studio.dart';

class Adjust extends StatelessWidget {
  const Adjust({super.key, required this.sample});
  final Sample sample;
  @override
  Widget build(BuildContext context) {
    final s = sample;
    final text = s.ink.suggest(s.paper, s.threshold);
    final bg = s.paper.suggest(s.ink, s.threshold);
    final alternatives = <String, Sample>{
      if (text != null) 'Cambiar texto': s.recolor(text, s.paper),
      if (bg != null) 'Cambiar fondo': s.recolor(s.ink, bg),
      if (text == null && bg == null)
        'Cambiar ambos': s.recolor(Ink.parse('000'), Ink.parse('FFF')),
    };
    return Scaffold(
      appBar: AppBar(title: const Text('Ajustes')),
      body: SafeArea(
        child: Paper([
          Text('Antes · ${s.displayRatio}:1', style: heading),
          gap,
          Text('${s.ink.hex} sobre ${s.paper.hex} · ${s.target}'),
          gap,
          Text(
            text == null && bg == null
                ? 'Cambiar un solo color no alcanza la meta. Prueba con blanco y negro.'
                : 'Mezclamos un color con blanco o negro hasta alcanzar el mínimo. Elige una vista previa.',
          ),
          for (final option in alternatives.entries) ...[
            gap,
            Text(option.key, style: label),
            Text('${option.value.ink.hex} sobre ${option.value.paper.hex}'),
            gap,
            Preview(option.value),
            gap,
            FilledButton(
              onPressed: () => Navigator.pop(context, option.value),
              child: Text(
                'Aplicar ${option.key == "Cambiar texto"
                    ? "texto"
                    : option.key == "Cambiar fondo"
                    ? "fondo"
                    : "ambos"}',
              ),
            ),
          ],
        ]),
      ),
    );
  }
}

class Gallery extends StatefulWidget {
  const Gallery({super.key, required this.shelf});
  final Shelf shelf;
  @override
  State<Gallery> createState() => _GalleryState();
}

class _GalleryState extends State<Gallery> {
  bool review = false;
  @override
  Widget build(BuildContext context) {
    final shelf = widget.shelf;
    return ListenableBuilder(
      listenable: shelf,
      builder: (context, _) {
        final visible = shelf.items.where((item) => !review || !item.passes);
        return Paper([
          const Text('Mis combinaciones', style: heading),
          gap,
          Wrap(
            spacing: 8,
            children: [
              ChoiceChip(
                label: const Text('Todas'),
                selected: !review,
                onSelected: (_) => setState(() => review = false),
              ),
              ChoiceChip(
                label: const Text('Por revisar'),
                selected: review,
                onSelected: (_) => setState(() => review = true),
              ),
            ],
          ),
          gap,
          if (shelf.busy)
            const LinearProgressIndicator(
              semanticsLabel: 'Actualizando muestras',
            ),
          if (shelf.error != null)
            Panel(
              Column(
                children: [
                  Text(shelf.error!),
                  TextButton(
                    onPressed: shelf.load,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            ),
          if (!shelf.busy && shelf.error == null && visible.isEmpty)
            Panel(
              Text(
                review
                    ? 'Sin combinaciones pendientes.'
                    : 'Guarda tu primera combinación desde el taller.',
              ),
            ),
          for (final s in visible) ...[
            Card(
              color: Colors.white,
              elevation: 0,
              clipBehavior: Clip.antiAlias,
              margin: EdgeInsets.zero,
              child: InkWell(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => Detail(item: s, shelf: shelf),
                  ),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Row(
                    children: [
                      ExcludeSemantics(
                        child: Container(
                          alignment: Alignment.center,
                          width: 60,
                          height: 72,
                          decoration: BoxDecoration(
                            color: paintInk(s.paper),
                            borderRadius: BorderRadius.circular(14),
                            border: Border.all(color: const Color(0xffE2DFEB)),
                          ),
                          child: Text(
                            'Aa',
                            style: heading.copyWith(color: paintInk(s.ink)),
                            textScaler: TextScaler.noScaling,
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(s.name, style: label),
                            Text(s.target),
                            Text(
                              '${s.displayRatio}:1 · ${s.result}',
                              style: const TextStyle(
                                color: violet,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(Icons.chevron_right),
                    ],
                  ),
                ),
              ),
            ),
            gap,
          ],
          const Text(
            'Muestras sintéticas · SQLite en MobileLab',
            textAlign: TextAlign.center,
          ),
        ]);
      },
    );
  }
}

class Detail extends StatelessWidget {
  const Detail({super.key, required this.item, required this.shelf});
  final Sample item;
  final Shelf shelf;
  @override
  Widget build(BuildContext context) => ListenableBuilder(
    listenable: shelf,
    builder: (context, _) {
      final s = shelf.items.where((v) => v.id == item.id).firstOrNull ?? item;
      return Scaffold(
        appBar: AppBar(title: const Text('Ficha de contraste')),
        body: SafeArea(
          child: Paper([
            Text(s.name, style: heading),
            gap,
            Preview(s),
            gap,
            Panel(
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Texto ${s.ink.hex} · Fondo ${s.paper.hex}'),
                  gap,
                  for (final g in Goal.values)
                    for (final size in [false, true])
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: 6),
                        child: Text(
                          '${g.label} · ${size ? "Grande" : "Normal"} · ${size ? g.large : g.normal}:1  —  ${s.ratio >= (size ? g.large : g.normal) ? "Cumple" : "Revisar"}',
                        ),
                      ),
                ],
              ),
            ),
            gap,
            FilledButton.icon(
              onPressed: shelf.busy
                  ? null
                  : () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (ctx) => Scaffold(
                          appBar: AppBar(title: const Text('Taller')),
                          body: SafeArea(
                            child: Editor(
                              original: s,
                              shelf: shelf,
                              afterSave: () => Navigator.pop(ctx),
                            ),
                          ),
                        ),
                      ),
                    ),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('Editar'),
            ),
            TextButton.icon(
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: s.report));
                if (context.mounted) {
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('Ficha copiada')),
                  );
                }
              },
              icon: const Icon(Icons.copy),
              label: const Text('Copiar ficha'),
            ),
            if (shelf.error != null) Text(shelf.error!),
            TextButton.icon(
              onPressed: shelf.busy
                  ? null
                  : () async {
                      final confirmed = await showDialog<bool>(
                        context: context,
                        builder: (ctx) => AlertDialog(
                          title: const Text('¿Eliminar muestra?'),
                          content: Text(
                            'Se eliminará «${s.name}» de MobileLab.',
                          ),
                          actions: [
                            TextButton(
                              onPressed: () => Navigator.pop(ctx, false),
                              child: const Text('Cancelar'),
                            ),
                            FilledButton(
                              onPressed: () => Navigator.pop(ctx, true),
                              child: const Text('Eliminar'),
                            ),
                          ],
                        ),
                      );
                      if (confirmed == true &&
                          await shelf.remove(s.id) &&
                          context.mounted) {
                        Navigator.pop(context);
                      }
                    },
              icon: const Icon(Icons.delete_outline),
              label: const Text('Eliminar muestra'),
            ),
          ]),
        ),
      );
    },
  );
}

class Guide extends StatelessWidget {
  const Guide({super.key});
  @override
  Widget build(BuildContext context) => const Paper([
    Text('Cómo leer la escala', style: heading),
    gap,
    Panel(
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('WCAG 2.2 · Texto', style: label),
          gap,
          Text('AA     Normal 4.5:1   ·   Grande 3:1'),
          gap,
          Text('AAA   Normal 7:1      ·   Grande 4.5:1'),
        ],
      ),
    ),
    gap,
    Text('¿Cuándo es grande?', style: label),
    gap,
    Text(
      'En la referencia web, a partir de 18 puntos o de 14 en negrita. El tamaño de la vista previa es ilustrativo. Si dudas, usa Normal.',
    ),
    gap,
    Text('Una diferencia pequeña', style: label),
    gap,
    Text(
      'Prueba #777777 sobre blanco y elige AA normal. La relación es 4.47:1 al truncar. Cambia el texto a #767676 para superar el mínimo.',
    ),
    gap,
    Text('Qué mide el taller', style: label),
    gap,
    Text(
      'Comparamos la luminancia relativa de dos colores sRGB opacos. Mostramos dos decimales truncados y evaluamos con el valor completo. No se consideran imágenes, opacidad, degradados ni el resto de requisitos de accesibilidad.',
    ),
    gap,
    Text(
      'La biblioteca necesita MobileLab en ejecución. Puedes calcular el contraste aunque el servicio esté detenido.',
    ),
  ]);
}
