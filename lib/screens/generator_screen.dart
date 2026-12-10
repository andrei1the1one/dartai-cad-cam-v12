import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import '../i18n/app_locale.dart';

import '../models/cutting_data.dart';
import '../models/machine_profile.dart';
import '../models/turning_part.dart';
import '../services/ai_settings.dart';
import '../services/drawing_extractor.dart';
import '../services/turning_generator.dart';
import 'ai_settings_screen.dart';
import 'result_screen.dart';

class _Row {
  _Row(String d, String z)
      : d = TextEditingController(text: d),
        z = TextEditingController(text: z);
  final TextEditingController d;
  final TextEditingController z;
  void dispose() {
    d.dispose();
    z.dispose();
  }
}

class GeneratorScreen extends StatefulWidget {
  const GeneratorScreen({super.key});

  @override
  State<GeneratorScreen> createState() => _GeneratorScreenState();
}

class _GeneratorScreenState extends State<GeneratorScreen> {
  final SettingsStore _store = SettingsStore();
  MachineProfile _machine = MachineProfile.supported.first;

  Uint8List? _image;
  String _imageName = '';
  String _mime = 'image/png';
  bool _busy = false;
  List<String> _aiNotes = [];

  final _name = TextEditingController(text: 'EXEMPLU');
  final _material = TextEditingController(text: '');
  final _stock = TextEditingController(text: '50');
  final _length = TextEditingController(text: '60');
  final List<_Row> _rows = [
    _Row('30', '0'),
    _Row('30', '-40'),
    _Row('50', '-40'),
    _Row('50', '-60'),
  ];

  bool _hasThread = false;
  bool _partOff = false;
  final _tMajor = TextEditingController(text: '30');
  final _tPitch = TextEditingController(text: '1.5');
  final _tLen = TextEditingController(text: '20');
  final _tStart = TextEditingController(text: '-5');

  bool _hasBore = false;
  bool _hasInnerThread = false;
  final _preDrill = TextEditingController(text: '');
  final List<_Row> _boreRows = [_Row('', '0'), _Row('', '')];
  final _iMajor = TextEditingController(text: '');
  final _iPitch = TextEditingController(text: '');
  final _iLen = TextEditingController(text: '');
  final _iStart = TextEditingController(text: '0');

  final Map<String, TextEditingController> _c = {
    for (final e in const {
      'rt': '1', 'ro': '1', 'ft': '2', 'fo': '2', 'tt': '3', 'to': '3',
      'pt': '4', 'po': '4', 'rvc': '200', 'rf': '0.25', 'doc': '2.0',
      'allow': '0.3', 'fvc': '220', 'ff': '0.1', 'rpm': '2000',
      'trpm': '500', 'tfc': '0.2', 'pvc': '120', 'pf': '0.08', 'pw': '3.0',
      'bt': '5', 'bo': '5', 'it': '6', 'io': '6', 'bvc': '150', 'bf': '0.15',
      'bff': '0.08', 'bdoc': '1.0', 'prog': '1000', 'wo': 'G54',
    }.entries)
      e.key: TextEditingController(text: e.value),
  };

  @override
  void dispose() {
    for (final c in [
      _name, _material, _stock, _length, _tMajor, _tPitch, _tLen, _tStart,
      _preDrill, _iMajor, _iPitch, _iLen, _iStart,
    ]) {
      c.dispose();
    }
    for (final r in _rows) {
      r.dispose();
    }
    for (final r in _boreRows) {
      r.dispose();
    }
    for (final c in _c.values) {
      c.dispose();
    }
    super.dispose();
  }

  static double _num(String s) => double.parse(s.trim().replaceAll(',', '.'));
  static String _fmt(double v) {
    final s = v.toStringAsFixed(3).replaceFirst(RegExp(r'\.?0+$'), '');
    return s.isEmpty ? '0' : s;
  }

  void _snack(String m) =>
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(m)));

  Future<void> _pickImage() async {
    final res = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const ['png', 'jpg', 'jpeg', 'webp'],
      withData: true,
    );
    final f = res?.files.single;
    if (f == null || f.bytes == null) return;
    final ext = (f.extension ?? '').toLowerCase();
    setState(() {
      _image = f.bytes;
      _imageName = f.name;
      _mime = ext == 'jpg' || ext == 'jpeg'
          ? 'image/jpeg'
          : ext == 'webp'
              ? 'image/webp'
              : 'image/png';
    });
  }

  Future<void> _openSettings() async {
    await Navigator.push<bool>(
      context,
      MaterialPageRoute(builder: (_) => AiSettingsScreen(store: _store)),
    );
  }

  Future<void> _extract() async {
    if (_image == null) {
      _snack('Alege mai întâi poza desenului.');
      return;
    }
    final settings = await _store.load();
    if (settings.provider.needsKey && settings.apiKey.trim().isEmpty) {
      _snack('Introdu cheia API în Setări AI.');
      await _openSettings();
      return;
    }
    setState(() => _busy = true);
    try {
      final r = await DrawingExtractor(settings)
          .extract(bytes: _image!, mimeType: _mime);
      if (!mounted) return;
      setState(() {
        if (r.name != null) _name.text = r.name!;
        if (r.material != null) _material.text = r.material!;
        if (r.stockDiameter != null) _stock.text = _fmt(r.stockDiameter!);
        if (r.totalLength != null) _length.text = _fmt(r.totalLength!);
        if (r.profile.isNotEmpty) {
          final old = List<_Row>.of(_rows);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            for (final row in old) {
              row.dispose();
            }
          });
          _rows
            ..clear()
            ..addAll(r.profile.map((p) => _Row(_fmt(p.d), _fmt(p.z))));
        }
        final t = r.thread;
        _hasThread = t != null;
        if (t != null) {
          _tMajor.text = _fmt(t.majorDiameter);
          _tPitch.text = _fmt(t.pitch);
          _tLen.text = _fmt(t.length);
          _tStart.text = _fmt(t.startZ);
        }
        if (r.boreProfile.isNotEmpty) {
          final old = List<_Row>.of(_boreRows);
          WidgetsBinding.instance.addPostFrameCallback((_) {
            for (final row in old) {
              row.dispose();
            }
          });
          _boreRows
            ..clear()
            ..addAll(r.boreProfile.map((p) => _Row(_fmt(p.d), _fmt(p.z))));
          _hasBore = true;
        }
        final it = r.innerThread;
        if (it != null) {
          _iMajor.text = _fmt(it.majorDiameter);
          _iPitch.text = _fmt(it.pitch);
          _iLen.text = _fmt(it.length);
          _iStart.text = _fmt(it.startZ);
          _hasInnerThread = true;
        }
        _aiNotes = [
          ...r.notes,
          if (r.boreProfile.isNotEmpty)
            'Alezaj citit din desen. Completează Ø pre-găurire (nu apare pe desen).',
          ...r.unreadable.map((u) => 'Necitibil: $u'),
          'Verifică TOATE valorile cu desenul înainte de generare.',
        ];
      });
    } on AiException catch (e) {
      _snack(e.message);
    } catch (e) {
      _snack('Eroare: $e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _generate() {
    final TurningPart part;
    final CuttingData cd;
    try {
      part = TurningPart(
        name: _name.text,
        material: _material.text,
        stockDiameter: _num(_stock.text),
        totalLength: _num(_length.text),
        profile: [for (final r in _rows) ProfilePoint(_num(r.d.text), _num(r.z.text))],
        thread: _hasThread
            ? ThreadSpec(
                majorDiameter: _num(_tMajor.text),
                pitch: _num(_tPitch.text),
                length: _num(_tLen.text),
                startZ: _num(_tStart.text),
              )
            : null,
        bore: _hasBore
            ? BoreSpec(
                preDrillDiameter: _num(_preDrill.text),
                profile: [
                  for (final r in _boreRows)
                    ProfilePoint(_num(r.d.text), _num(r.z.text)),
                ],
                thread: _hasInnerThread
                    ? InnerThreadSpec(
                        majorDiameter: _num(_iMajor.text),
                        pitch: _num(_iPitch.text),
                        length: _num(_iLen.text),
                        startZ: _num(_iStart.text),
                      )
                    : null,
              )
            : null,
        partOff: _partOff,
      );
      ToolSlot slot(String t, String o, String label) => ToolSlot(
            tool: int.parse(_c[t]!.text.trim()),
            offset: int.parse(_c[o]!.text.trim()),
            comment: label,
          );
      cd = CuttingData(
        rough: slot('rt', 'ro', 'DEGROSARE'),
        finish: slot('ft', 'fo', 'FINISARE'),
        thread: slot('tt', 'to', 'FILETARE'),
        partOff: slot('pt', 'po', 'RETEZARE'),
        bore: slot('bt', 'bo', 'ALEZARE'),
        innerThread: slot('it', 'io', 'FILET INTERIOR'),
        roughVc: _num(_c['rvc']!.text),
        roughFeed: _num(_c['rf']!.text),
        roughDepth: _num(_c['doc']!.text),
        allowance: _num(_c['allow']!.text),
        finishVc: _num(_c['fvc']!.text),
        finishFeed: _num(_c['ff']!.text),
        maxRpm: _num(_c['rpm']!.text),
        threadRpm: _num(_c['trpm']!.text),
        threadFirstCut: _num(_c['tfc']!.text),
        partOffVc: _num(_c['pvc']!.text),
        partOffFeed: _num(_c['pf']!.text),
        partOffWidth: _num(_c['pw']!.text),
        boreVc: _num(_c['bvc']!.text),
        boreFeed: _num(_c['bf']!.text),
        boreFinishFeed: _num(_c['bff']!.text),
        boreDepth: _num(_c['bdoc']!.text),
        programNumber: _c['prog']!.text.trim(),
        workOffset: _c['wo']!.text.trim().toUpperCase(),
      );
    } on FormatException {
      _snack('Una dintre valori nu este un număr valid.');
      return;
    }

    final cdErrors = cd.validate();
    if (cdErrors.isNotEmpty) {
      _snack(cdErrors.first);
      return;
    }
    if (cd.roughDepth <= 0 || cd.allowance < 0) {
      _snack('Adâncimea de așchiere trebuie să fie pozitivă.');
      return;
    }
    if (!RegExp(r'^G5[4-9]$').hasMatch(cd.workOffset) ||
        !RegExp(r'^\d{1,5}$').hasMatch(cd.programNumber)) {
      _snack('Decalaj G54–G59 și număr de program numeric (maxim 5 cifre).');
      return;
    }
    final errors = part.validate();
    if (errors.isNotEmpty) {
      showDialog<void>(
        context: context,
        builder: (_) => AlertDialog(
          title: Text(AppStrings.t('result')),
          content: SingleChildScrollView(
            child: Text(errors.map((e) => '• $e').join('\n')),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(AppStrings.t('close')),
            ),
          ],
        ),
      );
      return;
    }
    final gen = TurningGenerator(postProcessorFor(_machine.id)).generate(part, cd);
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => ResultScreen(
          machineName: _machine.name,
          programNumber: cd.programNumber,
          code: gen.code,
          warnings: gen.warnings,
        ),
      ),
    );
  }

  Widget _field(TextEditingController c, String label, {double width = 150}) =>
      SizedBox(
        width: width,
        child: TextField(
          controller: c,
          decoration: InputDecoration(
            labelText: label,
            border: const OutlineInputBorder(),
            isDense: true,
          ),
        ),
      );

  Widget _rowsEditor(List<_Row> rows) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < rows.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(width: 28, child: Text('${i + 1}')),
                  _field(rows[i].d, 'Ø'),
                  const SizedBox(width: 12),
                  _field(rows[i].z, 'Z'),
                  IconButton(
                    tooltip: AppStrings.t('delete_point'),
                    icon: const Icon(Icons.delete_outline),
                    onPressed: rows.length <= 2
                        ? null
                        : () => setState(() {
                              final removed = rows.removeAt(i);
                              WidgetsBinding.instance.addPostFrameCallback(
                                  (_) => removed.dispose());
                            }),
                  ),
                ],
              ),
            ),
          TextButton.icon(
            onPressed: () => setState(() => rows.add(_Row('', ''))),
            icon: const Icon(Icons.add),
            label: Text(AppStrings.t('add_point')),
          ),
        ],
      );

  Widget _card(String title, List<Widget> children) => Card(
        margin: const EdgeInsets.only(bottom: 16),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleMedium),
              const SizedBox(height: 12),
              ...children,
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Row(
          children: [
            Expanded(
              child: Text(AppStrings.t('turning_generator'),
                  style: Theme.of(context).textTheme.headlineMedium),
            ),
            IconButton(
              tooltip: AppStrings.t('ai_settings_label'),
              icon: const Icon(Icons.vpn_key_outlined),
              onPressed: _openSettings,
            ),
          ],
        ),
        const SizedBox(height: 12),
        _card(AppStrings.t('machine_section'), [
          DropdownButtonFormField<MachineProfile>(
            value: _machine,
            decoration: const InputDecoration(border: OutlineInputBorder()),
            items: [
              for (final m in MachineProfile.supported)
                DropdownMenuItem(value: m, child: Text(m.name)),
            ],
            onChanged: (m) {
              if (m != null) setState(() => _machine = m);
            },
          ),
        ]),
        _card(AppStrings.t('drawing_section'), [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              OutlinedButton.icon(
                onPressed: _busy ? null : _pickImage,
                icon: const Icon(Icons.image_outlined),
                label: Text(AppStrings.t('choose_image')),
              ),
              Text(_imageName.isEmpty ? AppStrings.t('no_image') : _imageName),
              FilledButton.icon(
                onPressed: _busy ? null : _extract,
                icon: _busy
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.auto_awesome),
                label: Text(_busy ? AppStrings.t('read_drawing') : AppStrings.t('read_with_ai')),
              ),
            ],
          ),
          if (_aiNotes.isNotEmpty) ...[
            const SizedBox(height: 12),
            for (final n in _aiNotes) Text('• $n'),
          ],
        ]),
        _card(AppStrings.t('part_section'), [
          Wrap(spacing: 12, runSpacing: 12, children: [
            _field(_name, AppStrings.t('part_name'), width: 220),
            _field(_material, AppStrings.t('material'), width: 220),
            _field(_stock, AppStrings.t('stock_diameter')),
            _field(_length, AppStrings.t('part_length')),
          ]),
          const SizedBox(height: 16),
          Text(AppStrings.t('finished_profile'),
              style: Theme.of(context).textTheme.labelLarge),
          const SizedBox(height: 8),
          for (var i = 0; i < _rows.length; i++)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Row(
                children: [
                  SizedBox(width: 28, child: Text('${i + 1}')),
                  _field(_rows[i].d, 'Ø'),
                  const SizedBox(width: 12),
                  _field(_rows[i].z, 'Z'),
                  IconButton(
                    tooltip: AppStrings.t('delete_point'),
                    icon: const Icon(Icons.delete_outline),
                    onPressed: _rows.length <= 2
                        ? null
                        : () => setState(() {
                              final removed = _rows.removeAt(i);
                              WidgetsBinding.instance.addPostFrameCallback(
                                  (_) => removed.dispose());
                            }),
                  ),
                ],
              ),
            ),
          TextButton.icon(
            onPressed: () => setState(() => _rows.add(_Row('', ''))),
            icon: const Icon(Icons.add),
            label: Text(AppStrings.t('add_point')),
          ),
          const Divider(),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(AppStrings.t('external_thread')),
            value: _hasThread,
            onChanged: (v) => setState(() => _hasThread = v),
          ),
          if (_hasThread)
            Wrap(spacing: 12, runSpacing: 12, children: [
              _field(_tMajor, 'Ø nominal'),
              _field(_tPitch, 'Pas'),
              _field(_tLen, 'Lungime'),
              _field(_tStart, 'Z start'),
            ]),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(AppStrings.t('parting')),
            value: _partOff,
            onChanged: (v) => setState(() => _partOff = v),
          ),
        ]),
        _card(AppStrings.t('bore_section'), [
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(AppStrings.t('internal_bore_title')),
            subtitle: const Text(
                'Profil în trepte, Ø necrescător spre fund, din pre-găurire existentă.'),
            value: _hasBore,
            onChanged: (v) => setState(() => _hasBore = v),
          ),
          if (_hasBore) ...[
            _field(_preDrill, 'Ø pre-găurire existentă (mm)', width: 260),
            const SizedBox(height: 12),
            Text(AppStrings.t('bore_profile'),
                style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 8),
            _rowsEditor(_boreRows),
            const Divider(),
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(AppStrings.t('internal_thread')),
              subtitle: const Text(
                  'Alezajul trebuie făcut la Ø minor = nominal − 1,0825 × pas.'),
              value: _hasInnerThread,
              onChanged: (v) => setState(() => _hasInnerThread = v),
            ),
            if (_hasInnerThread)
              Wrap(spacing: 12, runSpacing: 12, children: [
                _field(_iMajor, 'Ø nominal'),
                _field(_iPitch, 'Pas'),
                _field(_iLen, 'Lungime'),
                _field(_iStart, 'Z start'),
              ]),
          ],
        ]),
        _card(AppStrings.t('tool_data_section'), [
          Wrap(spacing: 12, runSpacing: 12, children: [
            _field(_c['rt']!, AppStrings.t('roughing_tool'), width: 110),
            _field(_c['ro']!, AppStrings.t('correction'), width: 110),
            _field(_c['ft']!, AppStrings.t('finishing_tool'), width: 110),
            _field(_c['fo']!, AppStrings.t('correction'), width: 110),
            _field(_c['tt']!, AppStrings.t('thread_tool'), width: 110),
            _field(_c['to']!, AppStrings.t('correction'), width: 110),
            _field(_c['pt']!, AppStrings.t('parting_tool'), width: 110),
            _field(_c['po']!, AppStrings.t('correction'), width: 110),
            _field(_c['bt']!, AppStrings.t('boring_tool'), width: 110),
            _field(_c['bo']!, AppStrings.t('correction'), width: 110),
            _field(_c['it']!, AppStrings.t('internal_thread_tool'), width: 110),
            _field(_c['io']!, AppStrings.t('correction'), width: 110),
          ]),
          const SizedBox(height: 12),
          Wrap(spacing: 12, runSpacing: 12, children: [
            _field(_c['rvc']!, AppStrings.t('rough_vc')),
            _field(_c['rf']!, AppStrings.t('rough_feed')),
            _field(_c['doc']!, AppStrings.t('depth_per_pass')),
            _field(_c['allow']!, AppStrings.t('finish_allowance')),
            _field(_c['fvc']!, AppStrings.t('finish_vc')),
            _field(_c['ff']!, AppStrings.t('finish_feed')),
            _field(_c['rpm']!, AppStrings.t('max_rpm')),
            _field(_c['trpm']!, AppStrings.t('thread_rpm')),
            _field(_c['tfc']!, AppStrings.t('thread_first_pass')),
            _field(_c['pvc']!, AppStrings.t('parting_vc')),
            _field(_c['pf']!, AppStrings.t('parting_feed')),
            _field(_c['pw']!, AppStrings.t('parting_width')),
            _field(_c['bvc']!, AppStrings.t('boring_vc')),
            _field(_c['bf']!, AppStrings.t('boring_rough_feed')),
            _field(_c['bff']!, AppStrings.t('boring_finish_feed')),
            _field(_c['bdoc']!, AppStrings.t('boring_depth')),
            _field(_c['prog']!, AppStrings.t('program_number')),
            _field(_c['wo']!, AppStrings.t('work_offset')),
          ]),
        ]),
        FilledButton.icon(
          onPressed: _generate,
          icon: const Icon(Icons.play_arrow),
          label: Text(AppStrings.t('generate_program')),
        ),
        const SizedBox(height: 8),
        Text(AppStrings.t('unverified_program')),
      ],
    );
  }
}
