import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_markdown_plus/flutter_markdown_plus.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import 'content.dart';

void main() => runApp(VaibhavApp(saved: SavedStore()));

Future<void> _launch(BuildContext context, String url) async {
  final messenger = ScaffoldMessenger.of(context);
  final uri = Uri.tryParse(url);
  var opened = false;
  try {
    opened = uri != null &&
        await launchUrl(uri, mode: LaunchMode.externalApplication);
  } on PlatformException {
    opened = false;
  }
  if (!opened) {
    messenger.showSnackBar(
        const SnackBar(content: Text('No app on this phone can open that.')));
  }
}

class VaibhavApp extends StatelessWidget {
  const VaibhavApp({super.key, required this.saved});

  final SavedStore saved;

  ThemeData _theme(Brightness brightness) => ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFFE08A00),
          brightness: brightness,
        ),
      );

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Vaibhav Hariramani',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        home: Shell(saved: saved),
      );
}

class Shell extends StatefulWidget {
  const Shell({super.key, required this.saved});

  final SavedStore saved;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int _tab = 0;
  List<Article> _articles = [];
  Set<String> _saved = {};

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final articles = await loadArticles(rootBundle);
    final saved = await widget.saved.load();
    if (mounted) {
      setState(() {
        _articles = articles;
        _saved = saved;
      });
    }
  }

  void _toggle(String id) {
    setState(() => _saved = _saved.contains(id)
        ? ({..._saved}..remove(id))
        : {..._saved, id});
    widget.saved.write(_saved);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(const ['Articles', 'Projects', 'About'][_tab])),
        body: SafeArea(
          child: IndexedStack(index: _tab, children: [
            ArticlesTab(articles: _articles, saved: _saved, onToggle: _toggle),
            const ProjectsTab(),
            const AboutTab(),
          ]),
        ),
        bottomNavigationBar: NavigationBar(
          selectedIndex: _tab,
          onDestinationSelected: (i) => setState(() => _tab = i),
          destinations: const [
            NavigationDestination(
                icon: Icon(Icons.article_outlined), label: 'Articles'),
            NavigationDestination(
                icon: Icon(Icons.code), label: 'Projects'),
            NavigationDestination(
                icon: Icon(Icons.person_outline), label: 'About'),
          ],
        ),
      );
}

class ArticlesTab extends StatefulWidget {
  const ArticlesTab({
    super.key,
    required this.articles,
    required this.saved,
    required this.onToggle,
  });

  final List<Article> articles;
  final Set<String> saved;
  final ValueChanged<String> onToggle;

  @override
  State<ArticlesTab> createState() => _ArticlesTabState();
}

class _ArticlesTabState extends State<ArticlesTab> {
  static const _savedFilter = 'Saved';
  String? _filter;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final topics = {for (final a in widget.articles) a.topic};
    final shown = widget.articles
        .where((a) =>
            a.matches(_query) &&
            (_filter == null ||
                (_filter == _savedFilter
                    ? widget.saved.contains(a.id)
                    : a.topic == _filter)))
        .toList();
    return Column(children: [
      Padding(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
        child: TextField(
          onChanged: (v) => setState(() => _query = v),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            hintText: 'Search articles',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
      ),
      SizedBox(
        height: 48,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          children: [
            for (final f in [null, _savedFilter, ...topics])
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: ChoiceChip(
                  label: Text(f ?? 'All'),
                  selected: _filter == f,
                  onSelected: (_) => setState(() => _filter = f),
                ),
              ),
          ],
        ),
      ),
      Expanded(
        child: shown.isEmpty
            ? const Center(child: Text('No articles here yet.'))
            : ListView.separated(
                padding: const EdgeInsets.symmetric(vertical: 8),
                itemCount: shown.length,
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (context, i) {
                  final a = shown[i];
                  final isSaved = widget.saved.contains(a.id);
                  return ListTile(
                    title: Text(a.title),
                    subtitle: Text(
                        '${a.summary}\n${a.topic}, ${a.minutes} min read'),
                    trailing: IconButton(
                      tooltip: isSaved ? 'Remove from saved' : 'Save',
                      icon: Icon(isSaved
                          ? Icons.bookmark
                          : Icons.bookmark_outline),
                      onPressed: () => widget.onToggle(a.id),
                    ),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                          builder: (_) => ArticlePage(article: a)),
                    ),
                  );
                },
              ),
      ),
    ]);
  }
}

class ArticlePage extends StatefulWidget {
  const ArticlePage({super.key, required this.article});

  final Article article;

  @override
  State<ArticlePage> createState() => _ArticlePageState();
}

class _ArticlePageState extends State<ArticlePage> {
  late final _body = loadArticleBody(rootBundle, widget.article.id);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.article.topic),
        actions: [
          IconButton(
            tooltip: 'Share',
            icon: const Icon(Icons.share_outlined),
            onPressed: () => SharePlus.instance.share(ShareParams(
              text: '${widget.article.title}\n'
                  'https://vaibhavhariramani.github.io/blogs/',
            )),
          ),
        ],
      ),
      body: FutureBuilder<String>(
        future: _body,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text('This article could not be opened.'));
          }
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          return Markdown(
            selectable: true,
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 40),
            data: '# ${widget.article.title}\n\n${snapshot.data}',
            onTapLink: (_, href, _) =>
                href == null ? null : _launch(context, href),
            styleSheet: MarkdownStyleSheet.fromTheme(theme).copyWith(
              p: theme.textTheme.bodyLarge?.copyWith(height: 1.5),
              code: theme.textTheme.bodyMedium?.copyWith(
                fontFamily: 'monospace',
                backgroundColor: theme.colorScheme.surfaceContainerHighest,
              ),
              codeblockDecoration: BoxDecoration(
                color: theme.colorScheme.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(8),
              ),
            ),
          );
        },
      ),
    );
  }
}

class ProjectsTab extends StatelessWidget {
  const ProjectsTab({super.key});

  @override
  Widget build(BuildContext context) {
    final groups = {for (final p in projects) p.group};
    return ListView(children: [
      for (final g in groups) ...[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 20, 16, 4),
          child: Text(g, style: Theme.of(context).textTheme.titleMedium),
        ),
        for (final p in projects.where((p) => p.group == g))
          ListTile(
            title: Text(p.title),
            subtitle: Text(p.summary),
            trailing: const Icon(Icons.open_in_new, size: 20),
            onTap: () => _launch(context, p.url),
          ),
      ],
    ]);
  }
}

class AboutTab extends StatelessWidget {
  const AboutTab({super.key});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ListView(padding: const EdgeInsets.all(20), children: [
      const Center(
        child: CircleAvatar(
          radius: 56,
          backgroundImage: AssetImage('assets/profile.jpg'),
        ),
      ),
      const SizedBox(height: 16),
      Text('Vaibhav Hariramani',
          style: text.headlineSmall, textAlign: TextAlign.center),
      const SizedBox(height: 16),
      Text(
        'I have always been the kind of developer who learns by building. '
        'What started with IoT, Android, machine learning and computer vision '
        'turned into a career around cloud infrastructure, DevOps, SRE, '
        'distributed systems and AI.\n\n'
        'I have worked at Jaguar Land Rover, Avaya, 42Gears and OneWorld, and '
        'completed my MSc in Computer Science at University College Dublin.',
        style: text.bodyLarge?.copyWith(height: 1.5),
      ),
      const SizedBox(height: 16),
      for (final (label, url) in links)
        ListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          trailing: const Icon(Icons.open_in_new, size: 20),
          onTap: () => _launch(context, url),
        ),
      const Divider(),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Privacy policy'),
        subtitle: const Text('This app collects no data.'),
        onTap: () => _launch(context, privacyPolicyUrl),
      ),
      ListTile(
        contentPadding: EdgeInsets.zero,
        title: const Text('Open source licences'),
        onTap: () => showLicensePage(
            context: context, applicationName: 'Vaibhav Hariramani'),
      ),
    ]);
  }
}
