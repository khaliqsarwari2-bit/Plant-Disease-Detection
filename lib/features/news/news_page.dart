import 'package:farmer/features/news/util/news_card.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:url_launcher/url_launcher.dart';

import 'data/news_repository.dart';
import 'domain/news_article.dart';

class NewsPage extends StatefulWidget {
  const NewsPage({super.key});

  @override
  State<NewsPage> createState() => _NewsPageState();
}

class _NewsPageState extends State<NewsPage> {
  final NewsRepository _repository = NewsRepository();
  final TextEditingController _searchController = TextEditingController();

  late Future<List<NewsArticle>> _newsFuture;

  String _selectedCategory = 'All';

  final Map<String, String> _categories = {
    'All': 'agriculture OR farming',
    'Farming': 'farming OR farmers',
    'Crops': 'crops OR crop production',
    'Technology': 'agricultural technology OR precision agriculture',
  };

  @override
  void initState() {
    super.initState();
    _newsFuture = _repository.getNews();
  }

  void _loadNews({String? query}) {
    final searchQuery =
        query ?? _categories[_selectedCategory] ?? 'agriculture OR farming';

    setState(() {
      _newsFuture = _repository.getNews(query: searchQuery);
    });
  }

  void _searchNews(String value) {
    final query = value.trim();

    if (query.isEmpty) {
      _loadNews();
      return;
    }

    setState(() {
      _selectedCategory = '';
      _newsFuture = _repository.getNews(query: query);
    });
  }

  Future<void> _openArticle(NewsArticle article) async {
    final url = article.url;

    if (url == null || url.isEmpty) return;

    final uri = Uri.tryParse(url);

    if (uri == null || (uri.scheme != 'https' && uri.scheme != 'http')) {
      return;
    }

    try {
      await launchUrl(
        uri,
        mode: LaunchMode.externalApplication,
      );
    } catch (_) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not open the article.'),
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    _repository.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const green = Color(0xFF168653);

    return Scaffold(
      backgroundColor: const Color(0xFFF6F8F6),
      appBar: AppBar(
        title: const Text(
          'Agriculture News',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        backgroundColor: const Color(0xFF12B981),
        surfaceTintColor: Colors.transparent,
        actions: [
          IconButton(
            onPressed: () => _loadNews(),
            icon: const Icon(Icons.refresh),
            tooltip: 'Refresh news',
          ),
        ],
      ),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 18, 16, 12),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: _searchNews,
                decoration: InputDecoration(
                  hintText: 'Search agriculture news...',
                  prefixIcon: const Icon(Icons.search),
                  suffixIcon: IconButton(
                    onPressed: () => _searchNews(
                      _searchController.text,
                    ),
                    icon: const Icon(Icons.arrow_forward),
                  ),
                  filled: true,
                  fillColor: Colors.white,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(16),
                    borderSide: BorderSide.none,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 48,
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                scrollDirection: Axis.horizontal,
                children: _categories.keys.map((category) {
                  final selected = _selectedCategory == category;

                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(category),
                      selected: selected,
                      selectedColor: green,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: selected ? Colors.white : Colors.black87,
                        fontWeight: FontWeight.w600,
                      ),
                      onSelected: (_) {
                        setState(() {
                          _selectedCategory = category;
                          _searchController.clear();
                        });

                        _loadNews();
                      },
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 12),
            Expanded(
              child: FutureBuilder<List<NewsArticle>>(
                future: _newsFuture,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: green,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildError();
                  }

                  final articles = snapshot.data ?? [];

                  if (articles.isEmpty) {
                    return _buildEmpty();
                  }

                  return RefreshIndicator(
                    color: green,
                    onRefresh: () async {
                      _loadNews();
                      await _newsFuture;
                    },
                    child: ListView.builder(
                      padding: const EdgeInsets.fromLTRB(
                        16,
                        4,
                        16,
                        24,
                      ),
                      itemCount: articles.length,
                      itemBuilder: (context, index) {
                        return NewsCard(
                          article: articles[index],
                          onTap: () => _openArticle(
                            articles[index],
                          ),
                        );
                      },
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildError() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.cloud_off_outlined,
              size: 58,
              color: Colors.grey,
            ),
            const SizedBox(height: 16),
            const Text(
              'Unable to load news',
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Check your internet connection or try again later.',
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: 18),
            FilledButton.icon(
              onPressed: () => _loadNews(),
              icon: const Icon(Icons.refresh),
              label: const Text('Try again'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty() {
    return const Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.newspaper_outlined,
            size: 64,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            'No news articles found',
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 6),
          Text('Try another search term.'),
        ],
      ),
    );
  }
}
