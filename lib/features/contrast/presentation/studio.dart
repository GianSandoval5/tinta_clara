import 'package:material_ui/material_ui.dart' hide Ink;
import 'package:flutter/services.dart';

import '../domain/ink.dart';
import 'shelf.dart';
part 'pages.dart';

const gap = SizedBox(height: 16);
const heading = TextStyle(
  fontSize: 26,
  fontWeight: FontWeight.w800,
  letterSpacing: -0.7,
);
const label = TextStyle(fontSize: 16, fontWeight: FontWeight.w700);
const violet = Color(0xff5233B1);
Color paintInk(Ink value) => Color(0xff000000 | value.rgb);

class Studio extends StatefulWidget {
  const Studio({required this.repository, super.key});
  final SampleRepository repository;
  @override
  State<Studio> createState() => _StudioState();
}

class _StudioState extends State<Studio> {
  late final shelf = Shelf(widget.repository)..load();
  int tab = 0;
  @override
  void dispose() {
    shelf.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    appBar: AppBar(
      title: const Row(
        children: [
          Icon(Icons.tonality_rounded, color: violet),
          SizedBox(width: 10),
          Flexible(
            child: Text(
              'Tinta Clara',
              style: TextStyle(
                fontWeight: FontWeight.w900,
                letterSpacing: -0.6,
              ),
            ),
          ),
        ],
      ),
      actions: [
        if (tab == 1)
          IconButton(
            tooltip: 'Actualizar muestras',
            onPressed: shelf.load,
            icon: const Icon(Icons.refresh),
          ),
      ],
    ),
    body: SafeArea(
      child: IndexedStack(
        index: tab,
        children: [
          Editor(shelf: shelf, afterSave: () => setState(() => tab = 1)),
          Gallery(shelf: shelf),
          const Guide(),
        ],
      ),
    ),
    bottomNavigationBar: NavigationBar(
      selectedIndex: tab,
      onDestinationSelected: (i) => setState(() => tab = i),
      destinations: const [
        NavigationDestination(icon: Icon(Icons.tune_rounded), label: 'Taller'),
        NavigationDestination(
          icon: Icon(Icons.style_outlined),
          label: 'Muestras',
        ),
        NavigationDestination(
          icon: Icon(Icons.menu_book_outlined),
          label: 'Guía',
        ),
      ],
    ),
  );
}

class Paper extends StatelessWidget {
  const Paper(this.children, {super.key});
  final List<Widget> children;
  @override
  Widget build(BuildContext context) => Align(
    alignment: Alignment.topCenter,
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 740),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 10, 20, 36),
        children: children,
      ),
    ),
  );
}

class Panel extends StatelessWidget {
  const Panel(this.child, {super.key, this.color = Colors.white});
  final Widget child;
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(22),
      border: Border.all(color: const Color(0xffE2DFEB)),
    ),
    padding: const EdgeInsets.all(18),
    child: child,
  );
}

class Preview extends StatelessWidget {
  const Preview(this.sample, {super.key});
  final Sample sample;
  @override
  Widget build(BuildContext context) {
    final s = sample;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          label: 'Muestra de texto ${s.ink.hex} sobre ${s.paper.hex}',
          excludeSemantics: true,
          child: Panel(
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Aa',
                  style: TextStyle(
                    fontSize: 58,
                    fontWeight: FontWeight.w800,
                    height: 1,
                    letterSpacing: -3,
                    color: paintInk(s.ink),
                  ),
                ),
                const SizedBox(height: 10),
                Text(
                  'Cada palabra cuenta.',
                  style: TextStyle(
                    color: paintInk(s.ink),
                    fontSize: s.large ? 26 : 16,
                    fontWeight: s.large ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
              ],
            ),
            color: paintInk(s.paper),
          ),
        ),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: Panel(
            Wrap(
              spacing: 20,
              runSpacing: 10,
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  '${s.displayRatio}:1',
                  style: heading.copyWith(color: Colors.white, fontSize: 32),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.passes ? 'Cumple' : 'Revisar',
                      style: label.copyWith(
                        color: s.passes
                            ? const Color(0xffCAFF9D)
                            : const Color(0xffFFCF9D),
                      ),
                    ),
                    Text(
                      'Mínimo ${s.threshold}:1',
                      style: const TextStyle(color: Colors.white),
                    ),
                  ],
                ),
              ],
            ),
            color: const Color(0xff25203B),
          ),
        ),
      ],
    );
  }
}

class Editor extends StatefulWidget {
  const Editor({
    super.key,
    required this.shelf,
    required this.afterSave,
    this.original,
  });
  final Sample? original;
  final Shelf shelf;
  final VoidCallback afterSave;
  @override
  State<Editor> createState() => _EditorState();
}

class _EditorState extends State<Editor> {
  late final name = TextEditingController(text: widget.original?.name);
  late final ink = TextEditingController(
    text: widget.original?.ink.hex ?? '#777777',
  );
  late final paper = TextEditingController(
    text: widget.original?.paper.hex ?? '#FFFFFF',
  );
  late Goal goal = widget.original?.goal ?? Goal.aa;
  late bool large = widget.original?.large ?? false;
  String id = 's-${DateTime.now().microsecondsSinceEpoch}';
  String? error;
  @override
  void dispose() {
    name.dispose();
    ink.dispose();
    paper.dispose();
    super.dispose();
  }

  Ink? read(TextEditingController controller) {
    try {
      return Ink.parse(controller.text);
    } on FormatException {
      return null;
    }
  }

  Widget field(String title, TextEditingController c) {
    final value = read(c);
    return TextField(
      controller: c,
      autocorrect: false,
      textCapitalization: TextCapitalization.characters,
      onChanged: (_) => setState(() => error = null),
      decoration: InputDecoration(
        labelText: title,
        errorText: value == null ? 'Ej. #6F42AD' : null,
        prefixIcon: Icon(
          Icons.circle,
          color: value == null ? Colors.grey : paintInk(value),
        ),
      ),
    );
  }

  void change(Sample s) => setState(() {
    ink.text = s.ink.hex;
    paper.text = s.paper.hex;
    error = null;
  });
  Future<void> commit() async {
    try {
      final s = Sample(
        id: widget.original?.id ?? id,
        name: name.text,
        ink: Ink.parse(ink.text),
        paper: Ink.parse(paper.text),
        goal: goal,
        large: large,
      );
      final ok = await widget.shelf.save(s);
      if (!mounted) return;
      if (!ok) {
        setState(
          () => error = widget.shelf.error ?? 'Espera a que termine la carga.',
        );
        return;
      }
      setState(() {
        name.clear();
        id = 's-${DateTime.now().microsecondsSinceEpoch}';
        error = null;
      });
      widget.afterSave();
    } on FormatException catch (e) {
      setState(() => error = e.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    final a = read(ink), b = read(paper);
    final s = a == null || b == null
        ? null
        : Sample(
            id: 'demo',
            name: 'Prueba',
            ink: a,
            paper: b,
            goal: goal,
            large: large,
          );
    final narrow =
        MediaQuery.sizeOf(context).width < 370 ||
        MediaQuery.textScalerOf(context).scale(16) > 19;
    final flip = IconButton(
      tooltip: 'Intercambiar colores',
      onPressed: s == null ? null : () => change(s.recolor(s.paper, s.ink)),
      icon: Icon(narrow ? Icons.swap_vert : Icons.swap_horiz),
    );
    return Paper([
      Text(
        widget.original == null ? 'Prueba el contraste' : 'Editar combinación',
        style: heading,
      ),
      gap,
      if (s != null)
        Preview(s)
      else
        const Panel(Text('Completa ambos colores para calcular el contraste.')),
      gap,
      if (narrow)
        Column(children: [field('Texto', ink), flip, field('Fondo', paper)])
      else
        Row(
          children: [
            Expanded(child: field('Texto', ink)),
            flip,
            Expanded(child: field('Fondo', paper)),
          ],
        ),
      gap,
      Wrap(
        spacing: 12,
        runSpacing: 8,
        children: [
          SegmentedButton<Goal>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: Goal.aa, label: Text('AA')),
              ButtonSegment(value: Goal.aaa, label: Text('AAA')),
            ],
            selected: {goal},
            onSelectionChanged: (v) => setState(() => goal = v.first),
          ),
          SegmentedButton<bool>(
            showSelectedIcon: false,
            segments: const [
              ButtonSegment(value: false, label: Text('Normal')),
              ButtonSegment(value: true, label: Text('Grande')),
            ],
            selected: {large},
            onSelectionChanged: (v) => setState(() => large = v.first),
          ),
        ],
      ),
      if (s != null && !s.passes) ...[
        gap,
        OutlinedButton.icon(
          icon: const Icon(Icons.auto_fix_high),
          label: const Text('Probar ajustes'),
          onPressed: () async {
            final result = await Navigator.push<Sample>(
              context,
              MaterialPageRoute(builder: (_) => Adjust(sample: s)),
            );
            if (mounted && result != null) change(result);
          },
        ),
      ],
      gap,
      TextField(
        controller: name,
        maxLength: 48,
        decoration: const InputDecoration(
          labelText: 'Nombre',
          hintText: 'Ej. Botón principal',
        ),
        onChanged: (_) => setState(() => error = null),
      ),
      if (error != null)
        Semantics(
          liveRegion: true,
          child: Text(error!, style: const TextStyle(color: Color(0xff9F241F))),
        ),
      ListenableBuilder(
        listenable: widget.shelf,
        builder: (context, _) => FilledButton.icon(
          onPressed: s == null || widget.shelf.busy ? null : commit,
          icon: const Icon(Icons.bookmark_add_outlined),
          label: Text(
            widget.original == null ? 'Guardar muestra' : 'Guardar cambios',
          ),
        ),
      ),
      gap,
      const Text(
        'Demo con datos sintéticos · MobileLab local',
        textAlign: TextAlign.center,
      ),
    ]);
  }
}
