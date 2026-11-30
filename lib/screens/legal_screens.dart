import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../config/api_config.dart';
import '../services/dastrass_api.dart';
import '../theme/app_theme.dart';

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.headerBar,
        foregroundColor: AppColors.textDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: const Text('О Dasrass'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Text(
          'Dasrass — доска объявлений в Таджикистане: грузовики, автобусы, запчасти, недвижимость, услуги и вакансии.\n\n'
          'В приложении можно искать объявления, публиковать свои, общаться с продавцами, сохранять избранное и смотреть видео-объявления.',
          style: TextStyle(
            color: AppColors.textDark.withValues(alpha: 0.88),
            height: 1.45,
            fontSize: 15,
          ),
        ),
      ),
    );
  }
}

/// Саҳифаҳои ҳуқуқӣ — ҳамон матн аз админка (мисли сайт /terms, /privacy).
class LegalDocumentScreen extends StatefulWidget {
  const LegalDocumentScreen({
    super.key,
    required this.slug,
    required this.fallbackTitle,
  });

  final String slug;
  final String fallbackTitle;

  @override
  State<LegalDocumentScreen> createState() => _LegalDocumentScreenState();
}

class _LegalDocumentScreenState extends State<LegalDocumentScreen> {
  bool _loading = true;
  String? _error;
  String _title = '';
  String _body = '';

  @override
  void initState() {
    super.initState();
    _title = widget.fallbackTitle;
    _load();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final data = await DastrassApi.instance.legalPage(widget.slug);
      if (!mounted) return;
      setState(() {
        _title = '${data['title'] ?? widget.fallbackTitle}'.trim().isEmpty
            ? widget.fallbackTitle
            : '${data['title']}'.trim();
        _body = '${data['body'] ?? ''}'.trim();
        _loading = false;
        if (_body.isEmpty) {
          _error = 'Текст ещё не заполнен в админке';
        }
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _loading = false;
        _error = 'Не удалось загрузить. Можно открыть страницу сайта.';
      });
    }
  }

  Future<void> _openOnSite() async {
    final uri = Uri.parse(ApiConfig.legalPageUrl(widget.slug));
    await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bgDark,
      appBar: AppBar(
        backgroundColor: AppColors.headerBar,
        foregroundColor: AppColors.textDark,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_rounded),
          onPressed: () => context.pop(),
        ),
        title: Text(_title),
        actions: [
          IconButton(
            tooltip: 'Открыть на сайте',
            onPressed: _openOnSite,
            icon: const Icon(Icons.open_in_browser_rounded),
          ),
        ],
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null && _body.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _error!,
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.textDark.withValues(alpha: 0.75),
                            height: 1.4,
                          ),
                        ),
                        const SizedBox(height: 16),
                        FilledButton.icon(
                          onPressed: _openOnSite,
                          icon: const Icon(Icons.open_in_browser_rounded),
                          label: const Text('Открыть на сайте'),
                        ),
                        const SizedBox(height: 8),
                        TextButton(
                          onPressed: _load,
                          child: const Text('Повторить'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: Text(
                    _body,
                    style: TextStyle(
                      color: AppColors.textDark.withValues(alpha: 0.88),
                      height: 1.45,
                      fontSize: 15,
                    ),
                  ),
                ),
    );
  }
}

class TermsScreen extends StatelessWidget {
  const TermsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentScreen(
      slug: 'terms',
      fallbackTitle: 'Пользовательское соглашение',
    );
  }
}

class PrivacyScreen extends StatelessWidget {
  const PrivacyScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const LegalDocumentScreen(
      slug: 'privacy',
      fallbackTitle: 'Политика конфиденциальности',
    );
  }
}
