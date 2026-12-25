import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

// Helmand Life & Agriculture Hub — Phase 1 (offline-first foundation)
// Creator: Mohammad Ziarmal. Content is bundled (assets/content_ps.json),
// user data (profile, bookmarks, reports, vaccination records) is stored
// only on the phone. Online accounts / expert answers / real AI model are
// Phase 2 — the app says so plainly and never fakes them.

const kDark = Color(0xFF0A4D2C);
const kGreen = Color(0xFF1B7A43);
const kLight = Color(0xFFE8F5EC);
const kGold = Color(0xFFF2C14E);

String lang = 'ps'; // ps | fa | en

const Map<String, Map<String, String>> tr = {
  'appName': {
    'ps': 'د هلمند د ژوند او کرنې مرکز',
    'fa': 'مرکز زندگی و زراعت هلمند',
    'en': 'Helmand Life & Agriculture Hub'
  },
  'welcome': {
    'ps': 'ښه راغلاست! دلته د کرنې، څارویو او روغتیا علمي معلومات بې انټرنېټه لوستلای سې.',
    'fa': 'خوش آمدید! اینجا معلومات علمی زراعت، حیوانات و صحت را بدون انترنت خوانده می‌توانید.',
    'en': 'Welcome! Read scientific farming, livestock and health information offline.'
  },
  'search': {'ps': 'لټون وکړه…', 'fa': 'جستجو…', 'en': 'Search…'},
  'home': {'ps': 'کور', 'fa': 'خانه', 'en': 'Home'},
  'bookmarks': {'ps': 'ساتل سوي', 'fa': 'ذخیره‌شده', 'en': 'Saved'},
  'reports': {'ps': 'راپورونه', 'fa': 'گزارش‌ها', 'en': 'Reports'},
  'profile': {'ps': 'پروفایل', 'fa': 'پروفایل', 'en': 'Profile'},
  'categories': {'ps': 'خدمتونه', 'fa': 'خدمات', 'en': 'Services'},
  'latest': {'ps': 'وروستي علمي مقالې', 'fa': 'آخرین مقالات علمی', 'en': 'Latest articles'},
  'announce': {'ps': 'خبرتیا', 'fa': 'اطلاعیه', 'en': 'Announcement'},
  'announceBody': {
    'ps': 'دا لومړۍ نسخه ده او بې انټرنېټه کار کوي. انلاین حساب، د کارپوه ځواب او اصلي AI به په دوهمه مرحله کي راسي.',
    'fa': 'این نسخه اول است و بدون انترنت کار می‌کند. حساب آنلاین، پاسخ کارشناس و AI واقعی در مرحله دوم می‌آید.',
    'en': 'This is Phase 1 and works offline. Online accounts, expert replies and real AI come in Phase 2.'
  },
  'expertAdvice': {'ps': 'د کارپوه مشوره', 'fa': 'مشوره کارشناس', 'en': 'Expert advice'},
  'expertBody': {
    'ps': 'ستونزه دي ولیکه او عکس ورسره واچوه. اوس راپور ستا په تلیفون کي ساتل کېږي؛ د کارپوه ځواب په دوهمه مرحله کي له سرور څخه راځي.',
    'fa': 'مشکل را بنویسید و عکس بگذارید. فعلاً گزارش در تلفن شما ذخیره می‌شود؛ پاسخ کارشناس در مرحله دوم از سرور می‌آید.',
    'en': 'Write your problem and add a photo. For now the report is saved on your phone; expert replies come from the server in Phase 2.'
  },
  'emergency': {
    'ps': 'بیړنی حالت: د څاروي سختې ناروغۍ یا د انسان بیړني حالت کي نږدې وترنر یا روغتیايي مرکز ته ژر ولاړ سه. دلته جعلي شمېره نه لیکو.',
    'fa': 'حالت عاجل: در بیماری سخت حیوان یا حالت عاجل انسان، زود به وترنر یا مرکز صحی نزدیک بروید. اینجا شماره جعلی نمی‌نویسیم.',
    'en': 'Emergency: for serious animal illness or a human emergency, go quickly to the nearest vet or health centre. We do not print fake numbers here.'
  },
  'aiTitle': {'ps': 'AI پیژندنه (لارښود)', 'fa': 'شناسایی AI (راهنما)', 'en': 'AI identification (guide)'},
  'about': {'ps': 'د پروژې په اړه', 'fa': 'درباره پروژه', 'en': 'About the project'},
  'source': {'ps': 'سرچینه', 'fa': 'منبع', 'en': 'Source'},
  'symptoms': {'ps': 'نښي', 'fa': 'نشانه‌ها', 'en': 'Symptoms'},
  'causes': {'ps': 'لاملونه', 'fa': 'علت‌ها', 'en': 'Causes'},
  'prevention': {'ps': 'مخنیوی', 'fa': 'پیشگیری', 'en': 'Prevention'},
  'care': {'ps': 'پاملرنه / لارښوونه', 'fa': 'مراقبت / رهنمایی', 'en': 'Care / guidance'},
  'summary': {'ps': 'لنډیز', 'fa': 'خلاصه', 'en': 'Summary'},
  'noResults': {'ps': 'څه ونه موندل سول', 'fa': 'چیزی یافت نشد', 'en': 'Nothing found'},
  'contentNote': {
    'ps': 'یادونه: محتوا اوس په پښتو ده؛ دري او انګلیسي ژباړه به ورو ورو زیاته سي.',
    'fa': 'یادداشت: محتوا فعلاً به پشتو است؛ ترجمه دری و انگلیسی کم‌کم اضافه می‌شود.',
    'en': 'Note: content is in Pashto for now; Dari and English translations will be added gradually.'
  },
  'save': {'ps': 'وساته', 'fa': 'ذخیره کن', 'en': 'Save'},
  'saved': {'ps': 'وساتل سو ✅', 'fa': 'ذخیره شد ✅', 'en': 'Saved ✅'},
  'delete': {'ps': 'حذف کړه', 'fa': 'حذف کن', 'en': 'Delete'},
  'addPhoto': {'ps': 'عکس واچوه', 'fa': 'عکس بگذار', 'en': 'Add photo'},
  'newReport': {'ps': 'نوی راپور', 'fa': 'گزارش جدید', 'en': 'New report'},
  'myRecords': {'ps': 'زما د واکسین ریکارډونه', 'fa': 'ریکاردهای واکسین من', 'en': 'My vaccination records'},
  'addRecord': {'ps': 'ریکارډ زیات کړه', 'fa': 'ریکارد اضافه کن', 'en': 'Add record'},
};

String t(String k) => tr[k]?[lang] ?? tr[k]?['ps'] ?? k;
bool get isRtl => lang != 'en';

class Item {
  final Map<String, dynamic> m;
  Item(this.m);
  String get id => '${m['id'] ?? ''}';
  String get module => '${m['module'] ?? ''}';
  String get title => '${m['title_ps'] ?? ''}';
  String get titleEn => '${m['title_en'] ?? ''}';
  String get scientific => '${m['scientific'] ?? ''}';
  String f(String k) => '${m[k] ?? ''}'.trim();
}

List<Item> allItems = [];

class ModuleInfo {
  final String id;
  final IconData icon;
  final Map<String, String> name;
  final Map<String, String> sub;
  const ModuleInfo(this.id, this.icon, this.name, this.sub);
  String get title => name[lang] ?? name['ps']!;
  String get subtitle => sub[lang] ?? sub['ps']!;
}

const modules = <ModuleInfo>[
  ModuleInfo('plants', Icons.eco,
      {'ps': 'نباتات او کرنه', 'fa': 'نباتات و زراعت', 'en': 'Plants & Agriculture'},
      {'ps': 'فصلونه، ناروغۍ، آفتونه', 'fa': 'محصولات، بیماری‌ها، آفات', 'en': 'Crops, diseases, pests'}),
  ModuleInfo('animals', Icons.pets,
      {'ps': 'څاروي او روغتیا يي', 'fa': 'حیوانات و صحت آن‌ها', 'en': 'Animal Health & Livestock'},
      {'ps': 'غوا، پسه، وزه، چرګ', 'fa': 'گاو، گوسفند، بز، مرغ', 'en': 'Cattle, sheep, goats, chickens'}),
  ModuleInfo('vaccination', Icons.vaccines,
      {'ps': 'واکسین', 'fa': 'واکسین', 'en': 'Vaccination'},
      {'ps': 'معلومات او زما ریکارډونه', 'fa': 'معلومات و ریکاردهای من', 'en': 'Information & my records'}),
  ModuleInfo('soil_water', Icons.water_drop,
      {'ps': 'خاوره او اوبه', 'fa': 'خاک و آب', 'en': 'Soil & Water'},
      {'ps': 'خاوره، اوبه لګول، مالګه', 'fa': 'خاک، آبیاری، شوری', 'en': 'Soil, irrigation, salinity'}),
  ModuleInfo('orchard', Icons.apple,
      {'ps': 'مېوې او باغونه', 'fa': 'میوه‌ها و باغ‌ها', 'en': 'Fruit & Orchards'},
      {'ps': 'انار، انګور، خرما', 'fa': 'انار، انگور، خرما', 'en': 'Pomegranate, grapes, dates'}),
  ModuleInfo('health', Icons.health_and_safety,
      {'ps': 'عامه روغتیا', 'fa': 'صحت عامه', 'en': 'Public Health'},
      {'ps': 'پاکوالی، اوبه، خواړه', 'fa': 'نظافت، آب، غذا', 'en': 'Hygiene, water, food'}),
  ModuleInfo('library', Icons.menu_book,
      {'ps': 'علمي کتابتون', 'fa': 'کتابخانه علمی', 'en': 'Scientific Library'},
      {'ps': 'مقالې او زده کړه', 'fa': 'مقالات و آموزش', 'en': 'Articles & learning'}),
  ModuleInfo('reports', Icons.support_agent,
      {'ps': 'راپور او کارپوه', 'fa': 'گزارش و کارشناس', 'en': 'Reports & Experts'},
      {'ps': 'ستونزه ولیکه، عکس واچوه', 'fa': 'مشکل را بنویسید، عکس بگذارید', 'en': 'Report a problem with a photo'}),
];

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  lang = prefs.getString('lang') ?? 'ps';
  try {
    final raw = await rootBundle.loadString('assets/content_ps.json');
    final data = jsonDecode(raw) as Map<String, dynamic>;
    allItems = (data['items'] as List)
        .map((e) => Item(Map<String, dynamic>.from(e as Map)))
        .toList();
  } catch (_) {
    allItems = [];
  }
  runApp(const HubApp());
}

class HubApp extends StatefulWidget {
  const HubApp({super.key});
  @override
  State<HubApp> createState() => _HubAppState();
}

class _HubAppState extends State<HubApp> {
  void setLang(String l) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('lang', l);
    setState(() => lang = l);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Helmand Life & Agriculture Hub',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: kGreen),
        scaffoldBackgroundColor: const Color(0xFFF4FAF5),
        useMaterial3: true,
      ),
      builder: (context, child) => Directionality(
        textDirection: isRtl ? TextDirection.rtl : TextDirection.ltr,
        child: child!,
      ),
      home: HomeShell(onLang: setLang),
    );
  }
}

class HomeShell extends StatefulWidget {
  final void Function(String) onLang;
  const HomeShell({super.key, required this.onLang});
  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int tab = 0;
  @override
  Widget build(BuildContext context) {
    final pages = [
      HomePage(onLang: widget.onLang, goTab: (i) => setState(() => tab = i)),
      const SearchPage(),
      const BookmarksPage(),
      const ReportsPage(),
      ProfilePage(onLang: widget.onLang),
    ];
    return Scaffold(
      body: pages[tab],
      bottomNavigationBar: NavigationBar(
        selectedIndex: tab,
        onDestinationSelected: (i) => setState(() => tab = i),
        destinations: [
          NavigationDestination(icon: const Icon(Icons.home), label: t('home')),
          NavigationDestination(icon: const Icon(Icons.search), label: t('search').replaceAll('…', '')),
          NavigationDestination(icon: const Icon(Icons.bookmark), label: t('bookmarks')),
          NavigationDestination(icon: const Icon(Icons.assignment), label: t('reports')),
          NavigationDestination(icon: const Icon(Icons.person), label: t('profile')),
        ],
      ),
    );
  }
}

Widget langSelector(void Function(String) onLang) {
  return SegmentedButton<String>(
    segments: const [
      ButtonSegment(value: 'ps', label: Text('پښتو')),
      ButtonSegment(value: 'fa', label: Text('دري')),
      ButtonSegment(value: 'en', label: Text('English')),
    ],
    selected: {lang},
    onSelectionChanged: (s) => onLang(s.first),
    style: const ButtonStyle(visualDensity: VisualDensity.compact),
  );
}

class HomePage extends StatelessWidget {
  final void Function(String) onLang;
  final void Function(int) goTab;
  const HomePage({super.key, required this.onLang, required this.goTab});

  @override
  Widget build(BuildContext context) {
    final articles = allItems.where((e) => e.module == 'library').take(3).toList();
    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 36, 16, 24),
      children: [
        Row(children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(16),
            child: Image.asset('assets/logo.png', width: 64, height: 64),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(t('appName'),
                  style: const TextStyle(fontSize: 21, fontWeight: FontWeight.bold, color: kDark)),
              const Text('Helmand Life & Agriculture Hub',
                  style: TextStyle(fontSize: 12, color: Colors.black54)),
            ]),
          ),
          IconButton(
            icon: const Icon(Icons.info_outline, color: kDark),
            onPressed: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AboutPage())),
          ),
        ]),
        const SizedBox(height: 12),
        Card(
          color: kDark,
          child: ListTile(
            leading: const CircleAvatar(
              radius: 26,
              backgroundImage: AssetImage('assets/creator.jpg'),
            ),
            title: const Text('جوړوونکی: محمد زیارمل',
                style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16)),
            subtitle: const Text('MOHAMMAD ZIARMAL • هلمند پوهنتون — بیولوژي',
                style: TextStyle(color: Colors.white70, fontSize: 12)),
            trailing: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Image.asset('assets/mz-logo.png', width: 44, height: 44, fit: BoxFit.cover),
            ),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AboutPage())),
          ),
        ),
        const SizedBox(height: 12),
        langSelector(onLang),
        if (lang != 'ps')
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(t('contentNote'), style: const TextStyle(fontSize: 12, color: Colors.black54)),
          ),
        const SizedBox(height: 12),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset('assets/hero.png', fit: BoxFit.cover),
        ),
        const SizedBox(height: 12),
        Text(t('welcome'), style: const TextStyle(fontSize: 15, height: 1.5)),
        const SizedBox(height: 12),
        Card(
          color: kLight,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(
                lang == 'en'
                    ? 'What is this app for?'
                    : lang == 'fa'
                        ? 'این اپلیکیشن برای چیست؟'
                        : 'دا اپلکیشن د څه لپاره دی؟',
                style: const TextStyle(
                    fontSize: 18, fontWeight: FontWeight.bold, color: kDark),
              ),
              const SizedBox(height: 8),
              Text(
                lang == 'en'
                    ? 'This app is for Helmand farmers, livestock owners, students and all our people. Here you learn, offline and in simple language: plant and animal health, vaccination information, soil and water care, orchard care, health education, a scientific library, and reporting your problem to experts.'
                    : lang == 'fa'
                        ? 'این اپلیکیشن برای دهقانان، مالداران، محصلان و همه مردم هلمند است. اینجا بدون انترنت و به زبان ساده یاد می‌گیرید: صحت نباتات و حیوانات، معلومات واکسین، مراقبت خاک و آب، باغداری، آموزش صحی، کتابخانه علمی و گزارش مشکل به کارشناسان.'
                        : 'دا اپلکیشن د هلمند د بزګرانو، د څارویو د خاوندانو، محصلینو او ټولو خلکو لپاره دی. دلته بې انټرنېټه او په ساده ژبه زده کوې: د نباتاتو او څارویو روغتیا، د واکسین معلومات، د خاورې او اوبو پاملرنه، باغونه، روغتیايي زده کړه، علمي کتابتون او کارپوه ته د ستونزې راپور.',
                style: const TextStyle(fontSize: 15, height: 1.7),
              ),
            ]),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          readOnly: true,
          onTap: () => goTab(1),
          decoration: InputDecoration(
            hintText: t('search'),
            prefixIcon: const Icon(Icons.search),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 16),
        Card(
          color: const Color(0xFFFFF6DB),
          child: ListTile(
            leading: const Icon(Icons.campaign, color: Color(0xFF9A6B00)),
            title: Text(t('announce'), style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t('announceBody')),
          ),
        ),
        const SizedBox(height: 16),
        Text(t('categories'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: kDark)),
        const SizedBox(height: 10),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.25,
          children: [
            for (final m in modules)
              InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () {
                  if (m.id == 'reports') {
                    goTab(3);
                  } else {
                    Navigator.push(context,
                        MaterialPageRoute(builder: (_) => ModulePage(module: m)));
                  }
                },
                child: Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(colors: [kDark, kGreen]),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(m.icon, color: kGold, size: 34),
                      const SizedBox(height: 8),
                      Text(m.title,
                          style: const TextStyle(
                              color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold)),
                      Text(m.subtitle,
                          style: const TextStyle(color: Colors.white70, fontSize: 12)),
                    ],
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 14),
        Card(
          color: kLight,
          child: ListTile(
            leading: const Icon(Icons.psychology, color: kDark, size: 32),
            title: Text(t('aiTitle'), style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(lang == 'en'
                ? 'Symptom checklist guidance — not a definite diagnosis.'
                : 'د نښو له مخې لارښوونه — قطعي تشخیص نه دی.'),
            trailing: const Icon(Icons.arrow_forward_ios, size: 16),
            onTap: () => Navigator.push(
                context, MaterialPageRoute(builder: (_) => const AiGuidePage())),
          ),
        ),
        Card(
          child: ListTile(
            leading: const Icon(Icons.support_agent, color: kGreen, size: 32),
            title: Text(t('expertAdvice'), style: const TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(t('expertBody')),
            onTap: () => goTab(3),
          ),
        ),
        const SizedBox(height: 14),
        Text(t('latest'),
            style: const TextStyle(fontSize: 19, fontWeight: FontWeight.bold, color: kDark)),
        for (final a in articles) ItemTile(item: a),
        const SizedBox(height: 10),
        Card(
          color: const Color(0xFFFDECEC),
          child: ListTile(
            leading: const Icon(Icons.emergency, color: Colors.red),
            subtitle: Text(t('emergency')),
          ),
        ),
      ],
    );
  }
}

class ItemTile extends StatelessWidget {
  final Item item;
  const ItemTile({super.key, required this.item});
  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        leading: const CircleAvatar(
            backgroundColor: kLight, child: Icon(Icons.eco, color: kGreen)),
        title: Text(item.title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          item.scientific.isNotEmpty ? item.scientific : item.titleEn,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        trailing: const Icon(Icons.arrow_forward_ios, size: 16),
        onTap: () => Navigator.push(
            context, MaterialPageRoute(builder: (_) => DetailPage(item: item))),
      ),
    );
  }
}

class ModulePage extends StatelessWidget {
  final ModuleInfo module;
  const ModulePage({super.key, required this.module});
  @override
  Widget build(BuildContext context) {
    final items = allItems.where((e) => e.module == module.id).toList();
    return Scaffold(
      appBar: AppBar(title: Text(module.title), backgroundColor: kDark, foregroundColor: Colors.white),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (module.id == 'vaccination') ...[
            FilledButton.icon(
              onPressed: () => Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const VaccRecordsPage())),
              icon: const Icon(Icons.note_alt),
              label: Text(t('myRecords')),
            ),
            const SizedBox(height: 12),
          ],
          if (items.isEmpty) Text(t('noResults')),
          for (final i in items) ItemTile(item: i),
        ],
      ),
    );
  }
}

class DetailPage extends StatefulWidget {
  final Item item;
  const DetailPage({super.key, required this.item});
  @override
  State<DetailPage> createState() => _DetailPageState();
}

class _DetailPageState extends State<DetailPage> {
  bool saved = false;
  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      final list = p.getStringList('bookmarks') ?? [];
      if (mounted) setState(() => saved = list.contains(widget.item.id));
    });
  }

  Future<void> toggle() async {
    final p = await SharedPreferences.getInstance();
    final list = p.getStringList('bookmarks') ?? [];
    if (list.contains(widget.item.id)) {
      list.remove(widget.item.id);
    } else {
      list.add(widget.item.id);
    }
    await p.setStringList('bookmarks', list);
    if (mounted) setState(() => saved = list.contains(widget.item.id));
  }

  Widget section(String title, String body) {
    if (body.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(title,
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: kDark)),
        const SizedBox(height: 6),
        Text(body, style: const TextStyle(fontSize: 15, height: 1.7)),
      ]),
    );
  }

  @override
  Widget build(BuildContext context) {
    final i = widget.item;
    return Scaffold(
      appBar: AppBar(
        title: Text(i.title),
        backgroundColor: kDark,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: Icon(saved ? Icons.bookmark : Icons.bookmark_border),
            onPressed: toggle,
          )
        ],
      ),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        if (i.scientific.isNotEmpty)
          Text(i.scientific,
              style: const TextStyle(fontStyle: FontStyle.italic, color: Colors.black54)),
        if (i.titleEn.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Text(i.titleEn, style: const TextStyle(color: Colors.black54)),
          ),
        section(t('summary'), i.f('summary_ps')),
        section(t('symptoms'), i.f('symptoms_ps')),
        section(t('causes'), i.f('causes_ps')),
        section(t('prevention'), i.f('prevention_ps')),
        section(t('care'), i.f('care_ps')),
        if (i.f('source').isNotEmpty)
          Text('${t('source')}: ${i.f('source')}',
              style: const TextStyle(fontSize: 12, color: Colors.black54)),
      ]),
    );
  }
}

class SearchPage extends StatefulWidget {
  const SearchPage({super.key});
  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  String q = '';
  @override
  Widget build(BuildContext context) {
    final results = q.trim().isEmpty
        ? <Item>[]
        : allItems
            .where((e) =>
                e.title.contains(q) ||
                e.titleEn.toLowerCase().contains(q.toLowerCase()) ||
                e.scientific.toLowerCase().contains(q.toLowerCase()) ||
                e.f('summary_ps').contains(q))
            .toList();
    return ListView(padding: const EdgeInsets.fromLTRB(16, 40, 16, 16), children: [
      TextField(
        autofocus: false,
        onChanged: (v) => setState(() => q = v),
        decoration: InputDecoration(
          hintText: t('search'),
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
        ),
      ),
      const SizedBox(height: 12),
      if (q.isNotEmpty && results.isEmpty) Text(t('noResults')),
      for (final i in results) ItemTile(item: i),
    ]);
  }
}

class BookmarksPage extends StatefulWidget {
  const BookmarksPage({super.key});
  @override
  State<BookmarksPage> createState() => _BookmarksPageState();
}

class _BookmarksPageState extends State<BookmarksPage> {
  List<Item> items = [];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final ids = p.getStringList('bookmarks') ?? [];
    if (mounted) {
      setState(() => items = allItems.where((e) => ids.contains(e.id)).toList());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(t('bookmarks')), backgroundColor: kDark, foregroundColor: Colors.white),
      body: RefreshIndicator(
        onRefresh: load,
        child: ListView(padding: const EdgeInsets.all(16), children: [
          if (items.isEmpty)
            Text(lang == 'en'
                ? 'No saved items yet. Tap the bookmark icon on any page.'
                : 'لا څه نه دي ساتل سوي. په هره صفحه کي د ساتلو نښه ووهه.'),
          for (final i in items) ItemTile(item: i),
        ]),
      ),
    );
  }
}

// ---------- Community reports (local, offline) ----------
class ReportsPage extends StatefulWidget {
  const ReportsPage({super.key});
  @override
  State<ReportsPage> createState() => _ReportsPageState();
}

class _ReportsPageState extends State<ReportsPage> {
  List<Map<String, dynamic>> reports = [];
  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList('reports') ?? [];
    if (mounted) {
      setState(() => reports =
          raw.map((e) => Map<String, dynamic>.from(jsonDecode(e) as Map)).toList());
    }
  }

  Future<void> saveAll() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('reports', reports.map(jsonEncode).toList());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(t('reports')), backgroundColor: kDark, foregroundColor: Colors.white),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: kGreen,
        foregroundColor: Colors.white,
        onPressed: () async {
          final r = await Navigator.push<Map<String, dynamic>>(
              context, MaterialPageRoute(builder: (_) => const ReportFormPage()));
          if (r != null) {
            reports.insert(0, r);
            await saveAll();
            setState(() {});
          }
        },
        icon: const Icon(Icons.add),
        label: Text(t('newReport')),
      ),
      body: ListView(padding: const EdgeInsets.all(16), children: [
        Card(
          color: const Color(0xFFFFF6DB),
          child: ListTile(leading: const Icon(Icons.info), subtitle: Text(t('expertBody'))),
        ),
        const SizedBox(height: 10),
        if (reports.isEmpty) Text(t('noResults')),
        for (int idx = 0; idx < reports.length; idx++)
          Card(
            child: ListTile(
              leading: const Icon(Icons.assignment, color: kGreen),
              title: Text('${reports[idx]['tracking']} — ${reports[idx]['type']}'),
              subtitle: Text(
                  '${reports[idx]['district']}\n${reports[idx]['desc']}\n${reports[idx]['date']}'),
              isThreeLine: true,
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  reports.removeAt(idx);
                  await saveAll();
                  setState(() {});
                },
              ),
            ),
          ),
      ]),
    );
  }
}

class ReportFormPage extends StatefulWidget {
  const ReportFormPage({super.key});
  @override
  State<ReportFormPage> createState() => _ReportFormPageState();
}

class _ReportFormPageState extends State<ReportFormPage> {
  String type = 'د نبات ناروغي';
  final district = TextEditingController();
  final desc = TextEditingController();
  String? photoPath;

  Future<void> pick() async {
    final x = await ImagePicker().pickImage(source: ImageSource.gallery, imageQuality: 70);
    if (x != null) setState(() => photoPath = x.path);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(t('newReport')), backgroundColor: kDark, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        DropdownButtonFormField<String>(
          value: type,
          decoration: const InputDecoration(labelText: 'ډول / Type', border: OutlineInputBorder()),
          items: const [
            DropdownMenuItem(value: 'د نبات ناروغي', child: Text('د نبات ناروغي')),
            DropdownMenuItem(value: 'د څاروي روغتیا', child: Text('د څاروي روغتیا')),
            DropdownMenuItem(value: 'کرنیزه ستونزه', child: Text('کرنیزه ستونزه')),
            DropdownMenuItem(value: 'بله پوښتنه', child: Text('بله پوښتنه')),
          ],
          onChanged: (v) => setState(() => type = v ?? type),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: district,
          decoration: const InputDecoration(
              labelText: 'ولسوالۍ / سیمه (District)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 14),
        TextField(
          controller: desc,
          maxLines: 5,
          decoration: const InputDecoration(
              labelText: 'ستونزه تشریح کړه (Description)', border: OutlineInputBorder()),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
            onPressed: pick, icon: const Icon(Icons.photo), label: Text(t('addPhoto'))),
        if (photoPath != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(File(photoPath!), height: 200, fit: BoxFit.cover)),
          ),
        const SizedBox(height: 20),
        FilledButton(
          onPressed: () {
            if (desc.text.trim().isEmpty) {
              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
                  content: Text('لومړی ستونزه ولیکه / Please write the problem first')));
              return;
            }
            final now = DateTime.now();
            final tracking =
                'HLH-${now.year}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}-${(now.millisecondsSinceEpoch % 100000)}';
            Navigator.pop(context, {
              'tracking': tracking,
              'type': type,
              'district': district.text.trim(),
              'desc': desc.text.trim(),
              'photo': photoPath ?? '',
              'date': now.toIso8601String().substring(0, 10),
              'status': 'local',
            });
          },
          child: Text(t('save')),
        ),
      ]),
    );
  }
}

// ---------- Vaccination records (local) ----------
class VaccRecordsPage extends StatefulWidget {
  const VaccRecordsPage({super.key});
  @override
  State<VaccRecordsPage> createState() => _VaccRecordsPageState();
}

class _VaccRecordsPageState extends State<VaccRecordsPage> {
  List<Map<String, dynamic>> records = [];
  final animal = TextEditingController();
  final vaccine = TextEditingController();
  final date = TextEditingController();
  final reminder = TextEditingController();

  @override
  void initState() {
    super.initState();
    load();
  }

  Future<void> load() async {
    final p = await SharedPreferences.getInstance();
    final raw = p.getStringList('vacc_records') ?? [];
    if (mounted) {
      setState(() => records =
          raw.map((e) => Map<String, dynamic>.from(jsonDecode(e) as Map)).toList());
    }
  }

  Future<void> saveAll() async {
    final p = await SharedPreferences.getInstance();
    await p.setStringList('vacc_records', records.map(jsonEncode).toList());
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime.now().toIso8601String().substring(0, 10);
    return Scaffold(
      appBar: AppBar(
          title: Text(t('myRecords')), backgroundColor: kDark, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Text(
            lang == 'en'
                ? 'Save your own animals\' vaccination records here. Ask a veterinarian for the right schedule — we do not invent schedules.'
                : 'د خپلو څارویو د واکسین ریکارډ دلته وساته. سم مهالوېش له وترنر څخه وپوښته — موږ مهالوېش نه جوړوو.'),
        const SizedBox(height: 14),
        TextField(
            controller: animal,
            decoration: const InputDecoration(
                labelText: 'څاروی (Animal)', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(
            controller: vaccine,
            decoration: const InputDecoration(
                labelText: 'واکسین (Vaccine)', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(
            controller: date,
            decoration: const InputDecoration(
                labelText: 'نېټه 2026-01-01 (Date)', border: OutlineInputBorder())),
        const SizedBox(height: 10),
        TextField(
            controller: reminder,
            decoration: const InputDecoration(
                labelText: 'یادونه نېټه 2026-02-01 (Reminder)', border: OutlineInputBorder())),
        const SizedBox(height: 14),
        FilledButton.icon(
          onPressed: () async {
            if (animal.text.trim().isEmpty || vaccine.text.trim().isEmpty) return;
            records.insert(0, {
              'animal': animal.text.trim(),
              'vaccine': vaccine.text.trim(),
              'date': date.text.trim(),
              'reminder': reminder.text.trim(),
            });
            await saveAll();
            animal.clear();
            vaccine.clear();
            date.clear();
            reminder.clear();
            setState(() {});
          },
          icon: const Icon(Icons.add),
          label: Text(t('addRecord')),
        ),
        const SizedBox(height: 18),
        for (int idx = 0; idx < records.length; idx++)
          Card(
            color: (records[idx]['reminder'] as String).isNotEmpty &&
                    (records[idx]['reminder'] as String).compareTo(today) <= 0
                ? const Color(0xFFFFF6DB)
                : null,
            child: ListTile(
              leading: const Icon(Icons.vaccines, color: kGreen),
              title: Text('${records[idx]['animal']} — ${records[idx]['vaccine']}'),
              subtitle: Text(
                  '${records[idx]['date']}  •  🔔 ${records[idx]['reminder']}'),
              trailing: IconButton(
                icon: const Icon(Icons.delete_outline),
                onPressed: () async {
                  records.removeAt(idx);
                  await saveAll();
                  setState(() {});
                },
              ),
            ),
          ),
      ]),
    );
  }
}

// ---------- AI guidance (rule-based, honest — no fake model) ----------
class AiGuidePage extends StatefulWidget {
  const AiGuidePage({super.key});
  @override
  State<AiGuidePage> createState() => _AiGuidePageState();
}

class _AiGuidePageState extends State<AiGuidePage> {
  String? photoPath;
  final Set<String> picked = {};
  static const symptoms = <String, String>{
    'ژيړي پاڼي': 'yellow leaves',
    'پر پاڼو ژيړ ټکي / زنګ': 'rust spots',
    'سپين پوډر پر پاڼو': 'powdery mildew',
    'په پاڼو سوري': 'holes in leaves',
    'سپين کوچني مچان': 'whitefly',
    'ميوه ورسته / چينجي پکي': 'fruit worm',
    'بوټی وچېږي': 'wilting',
    'څاروی نه خوري': 'animal not eating',
    'تبه / ګرمي': 'fever',
    'په خوله / پښو ټپونه': 'mouth/foot sores',
    'اسهال': 'diarrhoea',
    'ټوخی / ساه لنډي': 'coughing',
  };

  List<Item> results() {
    if (picked.isEmpty) return [];
    final scored = <MapEntry<Item, int>>[];
    for (final i in allItems) {
      var score = 0;
      final hay = '${i.title} ${i.f('symptoms_ps')} ${i.f('summary_ps')}';
      for (final s in picked) {
        for (final w in s.split(' ')) {
          if (w.length > 2 && hay.contains(w)) score++;
        }
      }
      if (score > 0) scored.add(MapEntry(i, score));
    }
    scored.sort((a, b) => b.value.compareTo(a.value));
    return scored.take(5).map((e) => e.key).toList();
  }

  @override
  Widget build(BuildContext context) {
    final res = results();
    return Scaffold(
      appBar: AppBar(
          title: Text(t('aiTitle')), backgroundColor: kDark, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Card(
          color: const Color(0xFFFFF6DB),
          child: ListTile(
            leading: const Icon(Icons.psychology, color: kDark),
            subtitle: Text(lang == 'en'
                ? 'Honest note: there is no trained AI model yet. This is a symptom checklist guide. A real offline AI model comes in a later phase, trained on teacher-verified Helmand photos. Results below are only possibilities (ښايي) — not a definite diagnosis. Consult an agricultural specialist or veterinarian.'
                : 'رښتيا خبره: لا روزل سوی AI ماډل نشته. دا د نښو د لېست لارښود دی. اصلي آفلاين AI به په بله مرحله کي راسي، د استاد په تاييد سوو هلمندي عکسونو به روزل کېږي. لاندي پايلې يوازي امکانات دي (ښايي) — قطعي تشخيص نه دی. له کرنيز کارپوه يا وترنر سره مشوره وکړه.'),
          ),
        ),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () async {
            final x = await ImagePicker()
                .pickImage(source: ImageSource.gallery, imageQuality: 70);
            if (x != null) setState(() => photoPath = x.path);
          },
          icon: const Icon(Icons.photo_camera),
          label: Text(t('addPhoto')),
        ),
        if (photoPath != null)
          Padding(
            padding: const EdgeInsets.only(top: 12),
            child: ClipRRect(
                borderRadius: BorderRadius.circular(16),
                child: Image.file(File(photoPath!), height: 220, fit: BoxFit.cover)),
          ),
        const SizedBox(height: 16),
        Text(lang == 'en' ? 'Choose the symptoms you see:' : 'کومي نښي چي وينې، وټاکه:',
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final s in symptoms.keys)
              FilterChip(
                label: Text(s),
                selected: picked.contains(s),
                onSelected: (v) => setState(() => v ? picked.add(s) : picked.remove(s)),
              ),
          ],
        ),
        const SizedBox(height: 18),
        if (picked.isNotEmpty)
          Text(lang == 'en' ? 'Possible matches (ښايي):' : 'ښايي دا وي (امکانات):',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: kDark)),
        if (picked.isNotEmpty && res.isEmpty) Text(t('noResults')),
        for (final i in res) ItemTile(item: i),
      ]),
    );
  }
}

// ---------- Local profile ----------
class ProfilePage extends StatefulWidget {
  final void Function(String) onLang;
  const ProfilePage({super.key, required this.onLang});
  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final name = TextEditingController();
  final district = TextEditingController();
  String category = 'بزګر';

  @override
  void initState() {
    super.initState();
    SharedPreferences.getInstance().then((p) {
      if (!mounted) return;
      setState(() {
        name.text = p.getString('profile_name') ?? '';
        district.text = p.getString('profile_district') ?? '';
        category = p.getString('profile_category') ?? 'بزګر';
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(t('profile')), backgroundColor: kDark, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(20),
            child: Image.asset('assets/logo.png', width: 90, height: 90),
          ),
        ),
        const SizedBox(height: 18),
        TextField(
            controller: name,
            decoration: const InputDecoration(
                labelText: 'نوم (Full name)', border: OutlineInputBorder())),
        const SizedBox(height: 12),
        DropdownButtonFormField<String>(
          value: category,
          decoration: const InputDecoration(
              labelText: 'ډول (Category)', border: OutlineInputBorder()),
          items: const [
            DropdownMenuItem(value: 'بزګر', child: Text('بزګر — Farmer')),
            DropdownMenuItem(value: 'د څارویو خاوند', child: Text('د څارویو خاوند — Livestock owner')),
            DropdownMenuItem(value: 'محصل', child: Text('محصل — Student')),
            DropdownMenuItem(value: 'کارپوه', child: Text('کارپوه — Expert')),
            DropdownMenuItem(value: 'عام کاروونکی', child: Text('عام کاروونکی — User')),
          ],
          onChanged: (v) => setState(() => category = v ?? category),
        ),
        const SizedBox(height: 12),
        TextField(
            controller: district,
            decoration: const InputDecoration(
                labelText: 'ولسوالۍ (District)', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        langSelector(widget.onLang),
        const SizedBox(height: 18),
        FilledButton(
          onPressed: () async {
            final p = await SharedPreferences.getInstance();
            await p.setString('profile_name', name.text.trim());
            await p.setString('profile_district', district.text.trim());
            await p.setString('profile_category', category);
            if (context.mounted) {
              ScaffoldMessenger.of(context)
                  .showSnackBar(SnackBar(content: Text(t('saved'))));
            }
          },
          child: Text(t('save')),
        ),
        const SizedBox(height: 16),
        Card(
          color: const Color(0xFFFFF6DB),
          child: ListTile(
            leading: const Icon(Icons.cloud_off),
            subtitle: Text(lang == 'en'
                ? 'This profile is saved only on your phone. Online account, expert replies and admin dashboard come in Phase 2 (Supabase, in the creator\'s name).'
                : 'دا پروفایل يوازي ستا په تليفون کي ساتل کېږي. انلاين حساب، د کارپوه ځواب او اډمين ډېش بورډ په دوهمه مرحله کي راځي (Supabase، د جوړوونکي په نوم).'),
          ),
        ),
        const SizedBox(height: 10),
        OutlinedButton.icon(
          onPressed: () => Navigator.push(
              context, MaterialPageRoute(builder: (_) => const AboutPage())),
          icon: const Icon(Icons.info),
          label: Text(t('about')),
        ),
      ]),
    );
  }
}

// ---------- About / creator ----------
class AboutPage extends StatelessWidget {
  const AboutPage({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
          title: Text(t('about')), backgroundColor: kDark, foregroundColor: Colors.white),
      body: ListView(padding: const EdgeInsets.all(18), children: [
        Center(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: Image.asset('assets/logo.png', width: 120, height: 120),
          ),
        ),
        const SizedBox(height: 14),
        Center(
          child: Text(t('appName'),
              textAlign: TextAlign.center,
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: kDark)),
        ),
        const Center(child: Text('Helmand Life & Agriculture Hub')),
        const SizedBox(height: 16),
        ClipRRect(
          borderRadius: BorderRadius.circular(24),
          child: Image.asset('assets/hero.png', fit: BoxFit.cover),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(18),
          decoration: BoxDecoration(
            gradient: const LinearGradient(colors: [kDark, kGreen]),
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: Image.asset('assets/creator.jpg',
                  width: 150, height: 190, fit: BoxFit.cover),
            ),
            const SizedBox(height: 12),
            const Text('جوړوونکی: محمد زیارمل',
                style: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold)),
            const Text('MOHAMMAD ZIARMAL',
                style: TextStyle(color: kGold, fontWeight: FontWeight.bold, letterSpacing: 1.2)),
            const SizedBox(height: 8),
            const Text('هلمند پوهنتون — د ښووني او روزني پوهنځی، بیولوژي څانګه',
                textAlign: TextAlign.center, style: TextStyle(color: Colors.white)),
            const SizedBox(height: 12),
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.asset('assets/mz-logo.png', width: 74, height: 74, fit: BoxFit.cover),
            ),
            const SizedBox(height: 12),
            const SelectableText('📱 WhatsApp: 0700979657',
                style: TextStyle(color: Colors.white, fontSize: 16)),
            const SelectableText('✉️ ziarmalsahabmohammadullah@gmail.com',
                style: TextStyle(color: Colors.white, fontSize: 13)),
          ]),
        ),
        const SizedBox(height: 18),
        const Text(
          'دا اپلکیشن د څه لپاره دی؟\n'
          'دا اپلکیشن د هلمند د بزګرانو، د څارویو د خاوندانو، محصلینو او ټولو خلکو لپاره دی، '
          'چي خلک په ساده ژبه او بې انټرنېټه علمي معلومات زده کړي: د نباتاتو او څارویو روغتیا، '
          'د واکسین معلومات، د خاورې او اوبو پاملرنه، باغونه، روغتیايي زده کړه، علمي کتابتون '
          'او کارپوه ته د ستونزې راپور.\n\n'
          'این اپلیکیشن برای دهقانان، مالداران، محصلان و همه مردم هلمند است تا بدون انترنت '
          'و به زبان ساده معلومات علمی بیاموزند.\n\n'
          'This app is for Helmand farmers, livestock owners, students and all our people, '
          'to learn scientific information offline in simple language.\n\n'
          'دا پروژه د هلمند خلکو، بزګرانو، د څارویو خاوندانو او محصلینو لپاره ده. '
          'لومړۍ نسخه بې انټرنېټه کار کوي: کرنه، څاروي، واکسین، خاوره او اوبه، '
          'باغونه، عامه روغتیا او علمي کتابتون.\n\n'
          'پوهنتون: هلمند پوهنتون (Helmand University)\n'
          'ډول: بیولوژي، کرنه، وترنري زده کړه او ډیجیټلي ټکنالوژي\n'
          'لارښود استاد: — (وروسته به ولیکل سي)\n\n'
          'یادونه: دا د محصل پروژه ده؛ د پوهنتون رسمي تایید لا نه دی سوی. '
          'علمي معلومات د FAO، WHO او WOAH په څېر سرچینو پر بنسټ دي او د استاد کتنې ته اړتیا لري.',
          style: TextStyle(fontSize: 15, height: 1.7),
        ),
      ]),
    );
  }
}
