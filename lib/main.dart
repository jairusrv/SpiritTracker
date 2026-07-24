import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'catalog.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const SpiritTrackerApp());
}

class SpiritTrackerApp extends StatefulWidget {
  const SpiritTrackerApp({super.key});

  @override
  State<SpiritTrackerApp> createState() => _SpiritTrackerAppState();
}

class _SpiritTrackerAppState extends State<SpiritTrackerApp> {
  LocaleCode _language = LocaleCode.es;

  @override
  void initState() {
    super.initState();
    _loadLanguage();
  }

  Future<void> _loadLanguage() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _language = LocaleCode.fromCode(prefs.getString('language') ?? 'es');
    });
  }

  Future<void> _setLanguage(LocaleCode language) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('language', language.code);
    setState(() => _language = language);
  }

  @override
  Widget build(BuildContext context) {
    final text = AppText(_language);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Spirit Tracker',
      theme: ThemeData(
        useMaterial3: true,
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xff74b7ff),
          brightness: Brightness.dark,
        ),
        scaffoldBackgroundColor: const Color(0xff0b111c),
      ),
      home: SpiritHomePage(
        text: text,
        language: _language,
        onLanguageChanged: _setLanguage,
      ),
    );
  }
}

class SpiritHomePage extends StatefulWidget {
  const SpiritHomePage({
    super.key,
    required this.text,
    required this.language,
    required this.onLanguageChanged,
  });

  final AppText text;
  final LocaleCode language;
  final ValueChanged<LocaleCode> onLanguageChanged;

  @override
  State<SpiritHomePage> createState() => _SpiritHomePageState();
}

class _SpiritHomePageState extends State<SpiritHomePage> {
  final _searchController = TextEditingController();
  final Set<String> _found = <String>{};
  final Set<String> _mastery = <String>{};
  String _statusFilter = 'all';
  String _typeFilter = 'all';
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _loadProgress();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _loadProgress() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _found
        ..clear()
        ..addAll(prefs.getStringList('found') ?? const <String>[]);
      _mastery
        ..clear()
        ..addAll(prefs.getStringList('mastery') ?? const <String>[]);
      _loaded = true;
    });
  }

  Future<void> _saveProgress() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('found', _found.toList()..sort());
    await prefs.setStringList('mastery', _mastery.toList()..sort());
  }

  void _toggleFound(String id) {
    setState(() {
      if (!_found.add(id)) {
        _found.remove(id);
      }
    });
    _saveProgress();
  }

  void _toggleMastery(String id) {
    setState(() {
      if (!_mastery.add(id)) {
        _mastery.remove(id);
      }
    });
    _saveProgress();
  }

  List<String> get _types {
    return spirits.map((spirit) => spirit.type).toSet().toList()..sort();
  }

  List<SpiritData> get _visibleSpirits {
    final query = _searchController.text.trim().toLowerCase();

    return spirits.where((spirit) {
      final isFound = _found.contains(spirit.id);
      final isMastered = _mastery.contains(spirit.id);
      final statusMatch = switch (_statusFilter) {
        'found' => isFound,
        'missing' => !isFound,
        'mastery' => isMastered,
        _ => true,
      };
      final typeMatch = _typeFilter == 'all' || spirit.type == _typeFilter;
      final searchMatch = query.isEmpty ||
          spirit.name.toLowerCase().contains(query) ||
          spirit.type.toLowerCase().contains(query) ||
          spirit.location.toLowerCase().contains(query);

      return statusMatch && typeMatch && searchMatch;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final text = widget.text;
    final foundCount = _found.length;
    final masteryCount = _mastery.length;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Spirit Tracker'),
        centerTitle: false,
      ),
      drawer: AppDrawer(
        text: text,
        language: widget.language,
        onLanguageChanged: widget.onLanguageChanged,
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : CustomScrollView(
              slivers: [
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        ProgressHeader(
                          text: text,
                          total: spirits.length,
                          found: foundCount,
                          mastery: masteryCount,
                        ),
                        const SizedBox(height: 12),
                        TextField(
                          controller: _searchController,
                          onChanged: (_) => setState(() {}),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: text.search,
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        const SizedBox(height: 12),
                        StatusFilters(
                          text: text,
                          selected: _statusFilter,
                          onSelected: (value) =>
                              setState(() => _statusFilter = value),
                        ),
                        const SizedBox(height: 8),
                        TypeFilters(
                          text: text,
                          types: _types,
                          selected: _typeFilter,
                          onSelected: (value) =>
                              setState(() => _typeFilter = value),
                        ),
                      ],
                    ),
                  ),
                ),
                SliverPadding(
                  padding: const EdgeInsets.fromLTRB(12, 6, 12, 96),
                  sliver: SliverGrid.builder(
                    gridDelegate:
                        const SliverGridDelegateWithMaxCrossAxisExtent(
                      maxCrossAxisExtent: 190,
                      mainAxisExtent: 292,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                    ),
                    itemCount: _visibleSpirits.length,
                    itemBuilder: (context, index) {
                      final spirit = _visibleSpirits[index];
                      return SpiritCard(
                        spirit: spirit,
                        text: text,
                        found: _found.contains(spirit.id),
                        mastery: _mastery.contains(spirit.id),
                        onFoundChanged: () => _toggleFound(spirit.id),
                        onMasteryChanged: () => _toggleMastery(spirit.id),
                      );
                    },
                  ),
                ),
              ],
            ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              FilledButton.icon(
                onPressed: () => setState(() {
                  _statusFilter = 'all';
                  _typeFilter = 'all';
                  _searchController.clear();
                }),
                icon: const Icon(Icons.refresh),
                label: Text(text.resetFilters),
              ),
              const SizedBox(height: 58),
            ],
          ),
        ),
      ),
    );
  }
}

class ProgressHeader extends StatelessWidget {
  const ProgressHeader({
    super.key,
    required this.text,
    required this.total,
    required this.found,
    required this.mastery,
  });

  final AppText text;
  final int total;
  final int found;
  final int mastery;

  @override
  Widget build(BuildContext context) {
    final percent = total == 0 ? 0.0 : found / total;

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Image.asset('assets/app_icon.png', width: 46, height: 46),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        text.progress,
                        style: Theme.of(context).textTheme.titleLarge,
                      ),
                      const Text('$catalogVersion • $catalogUpdatedAt'),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 14),
            LinearProgressIndicator(value: percent),
            const SizedBox(height: 12),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                InfoChip(label: text.total, value: '$total'),
                InfoChip(label: text.found, value: '$found'),
                InfoChip(label: text.missing, value: '${total - found}'),
                InfoChip(label: text.mastery, value: '$mastery'),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class InfoChip extends StatelessWidget {
  const InfoChip({super.key, required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Chip(
      label: Text('$label: $value'),
      side: const BorderSide(color: Color(0xff41628d)),
    );
  }
}

class StatusFilters extends StatelessWidget {
  const StatusFilters({
    super.key,
    required this.text,
    required this.selected,
    required this.onSelected,
  });

  final AppText text;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    final items = <String, String>{
      'all': text.all,
      'found': text.found,
      'missing': text.missing,
      'mastery': text.mastery,
    };

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: items.entries.map((entry) {
        return FilterChip(
          selected: selected == entry.key,
          label: Text(entry.value),
          onSelected: (_) => onSelected(entry.key),
        );
      }).toList(),
    );
  }
}

class TypeFilters extends StatelessWidget {
  const TypeFilters({
    super.key,
    required this.text,
    required this.types,
    required this.selected,
    required this.onSelected,
  });

  final AppText text;
  final List<String> types;
  final String selected;
  final ValueChanged<String> onSelected;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 42,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        itemCount: types.length + 1,
        separatorBuilder: (_, __) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final value = index == 0 ? 'all' : types[index - 1];
          final label = index == 0 ? text.allTypes : value;

          return FilterChip(
            selected: selected == value,
            label: Text(label),
            onSelected: (_) => onSelected(value),
          );
        },
      ),
    );
  }
}

class SpiritCard extends StatelessWidget {
  const SpiritCard({
    super.key,
    required this.spirit,
    required this.text,
    required this.found,
    required this.mastery,
    required this.onFoundChanged,
    required this.onMasteryChanged,
  });

  final SpiritData spirit;
  final AppText text;
  final bool found;
  final bool mastery;
  final VoidCallback onFoundChanged;
  final VoidCallback onMasteryChanged;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onFoundChanged,
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Column(
            children: [
              Stack(
                alignment: Alignment.topRight,
                children: [
                  Container(
                    height: 96,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color(0xffd9e9ff),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(8),
                      child: Image.asset(spirit.asset, fit: BoxFit.contain),
                    ),
                  ),
                  Checkbox(
                    value: found,
                    onChanged: (_) => onFoundChanged(),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              SizedBox(
                height: 48,
                child: Center(
                  child: Text(
                    spirit.name,
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                  ),
                ),
              ),
              Chip(
                visualDensity: VisualDensity.compact,
                label: Text(spirit.type),
              ),
              const Spacer(),
              OutlinedButton.icon(
                onPressed: onMasteryChanged,
                icon: Icon(
                  mastery ? Icons.check_box : Icons.check_box_outline_blank,
                  size: 18,
                ),
                label: Text(text.mastery),
              ),
              Text(
                spirit.location,
                style: Theme.of(context).textTheme.bodySmall,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class AppDrawer extends StatelessWidget {
  const AppDrawer({
    super.key,
    required this.text,
    required this.language,
    required this.onLanguageChanged,
  });

  final AppText text;
  final LocaleCode language;
  final ValueChanged<LocaleCode> onLanguageChanged;

  @override
  Widget build(BuildContext context) {
    return Drawer(
      child: SafeArea(
        child: ListView(
          padding: EdgeInsets.zero,
          children: [
            DrawerHeader(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Image.asset('assets/app_icon.png', width: 64, height: 64),
                  const SizedBox(height: 12),
                  Text(
                    'Spirit Tracker',
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  Text(text.createdBy),
                ],
              ),
            ),
            ListTile(
              leading: const Icon(Icons.language),
              title: Text(text.language),
              subtitle: Text(language.label),
            ),
            ListTile(
              title: const Text('Español'),
              trailing: language == LocaleCode.es
                  ? const Icon(Icons.check_circle)
                  : const Icon(Icons.circle_outlined),
              onTap: () => onLanguageChanged(LocaleCode.es),
            ),
            ListTile(
              title: const Text('English'),
              trailing: language == LocaleCode.en
                  ? const Icon(Icons.check_circle)
                  : const Icon(Icons.circle_outlined),
              onTap: () => onLanguageChanged(LocaleCode.en),
            ),
            const Divider(),
            ListTile(
              leading: const Icon(Icons.info_outline),
              title: Text(text.about),
              onTap: () => _showAbout(context, text),
            ),
            ListTile(
              leading: const Icon(Icons.mail_outline),
              title: Text(text.contact),
              onTap: () => _showContact(context, text),
            ),
          ],
        ),
      ),
    );
  }

  void _showAbout(BuildContext context, AppText text) {
    showAboutDialog(
      context: context,
      applicationName: 'Spirit Tracker',
      applicationVersion: '1.0.12+12',
      applicationIcon: Image.asset('assets/app_icon.png', width: 48),
      children: [
        Text(text.aboutBody),
        const SizedBox(height: 12),
        Text(text.disclaimer),
      ],
    );
  }

  void _showContact(BuildContext context, AppText text) {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(text.contact),
        content: const SelectableText('jairoriveravazquez@gmail.com'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(text.close),
          ),
        ],
      ),
    );
  }
}

enum LocaleCode {
  es('es', 'Español'),
  en('en', 'English');

  const LocaleCode(this.code, this.label);

  final String code;
  final String label;

  static LocaleCode fromCode(String code) {
    return LocaleCode.values.firstWhere(
      (value) => value.code == code,
      orElse: () => LocaleCode.es,
    );
  }
}

class AppText {
  AppText(this.locale);

  final LocaleCode locale;

  bool get _es => locale == LocaleCode.es;

  String get search => _es ? 'Buscar espíritu o tipo' : 'Search spirit or type';
  String get progress => _es ? 'Progreso del catálogo' : 'Catalog progress';
  String get total => _es ? 'Total' : 'Total';
  String get found => _es ? 'Encontrados' : 'Found';
  String get missing => _es ? 'Faltan' : 'Missing';
  String get mastery => _es ? 'Maestría' : 'Mastery';
  String get all => _es ? 'Todos' : 'All';
  String get allTypes => _es ? 'Todos los tipos' : 'All types';
  String get resetFilters => _es ? 'Limpiar filtros' : 'Clear filters';
  String get language => _es ? 'Idioma' : 'Language';
  String get about => _es ? 'Acerca de' : 'About';
  String get contact => _es ? 'Contacto' : 'Contact';
  String get close => _es ? 'Cerrar' : 'Close';
  String get createdBy => _es ? 'Creado por Jairo Rivera 2026' : 'Created by Jairo Rivera 2026';
  String get aboutBody => _es
      ? 'Spirit Tracker ayuda a marcar cuáles espíritus encontraste y cuáles ya tienen maestría.'
      : 'Spirit Tracker helps mark which spirits you found and which ones already have mastery.';
  String get disclaimer => _es
      ? 'Esta app no es oficial y no está afiliada, respaldada ni patrocinada por Epic Games o Fortnite.'
      : 'This app is unofficial and is not affiliated with, endorsed, or sponsored by Epic Games or Fortnite.';
}
