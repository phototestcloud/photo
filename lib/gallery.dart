import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'dynamic_page_background.dart';
import 'modern_app_bar.dart';
import 'page_intro_card.dart';
import 'responsive.dart';

class GalleryPage extends StatefulWidget {
  const GalleryPage({super.key});

  @override
  State<GalleryPage> createState() => _GalleryPageState();
}

class _GalleryPageState extends State<GalleryPage> {
  final List<String> categories = [
    'Бүгд',
    'Портрет',
    'Байгаль',
    'Хот',
    'Урлаг',
    'Гэр бүл',
  ];

  String selectedCategory = 'Бүгд';

  final List<Map<String, dynamic>> demoImages = [
    {
      'url': 'https://images.unsplash.com/photo-1543157145-f78c636d023d',
      'title': 'Байгалийн өнгө',
      'category': 'Байгаль',
      'likes': 124,
    },
    {
      'url': 'https://images.unsplash.com/photo-1469474968028-56623f02e42e',
      'title': 'Уулын харц',
      'category': 'Байгаль',
      'likes': 98,
    },
    {
      'url': 'https://images.unsplash.com/photo-1506748686214-e9df14d4d9d0',
      'title': 'Хотын дүр',
      'category': 'Хот',
      'likes': 76,
    },
    {
      'url': 'https://images.unsplash.com/photo-1500622944204-b135684e99fd',
      'title': 'Намрын өнгө',
      'category': 'Байгаль',
      'likes': 156,
    },
    {
      'url': 'https://images.unsplash.com/photo-1517457373958-b7bdd4587205',
      'title': 'Портрет',
      'category': 'Портрет',
      'likes': 245,
    },
    {
      'url': 'https://images.unsplash.com/photo-1557053910-d9eadeed1c58',
      'title': 'Урлагийн ажил',
      'category': 'Урлаг',
      'likes': 87,
    },
    {
      'url': 'https://images.unsplash.com/photo-1499336315816-097655dcfbda',
      'title': 'Хотын гэрэл',
      'category': 'Хот',
      'likes': 132,
    },
    {
      'url': 'https://images.unsplash.com/photo-1524504388940-b1c1722653e1',
      'title': 'Загварт',
      'category': 'Портрет',
      'likes': 278,
    },
    {
      'url': 'https://images.unsplash.com/photo-1581579438747-1dc8d17bbce4',
      'title': 'Гэр бүл',
      'category': 'Гэр бүл',
      'likes': 189,
    },
    {
      'url': 'https://images.unsplash.com/photo-1521776943084-9a3512bd6311',
      'title': 'Зун цагаан мөр',
      'category': 'Урлаг',
      'likes': 145,
    },
    {
      'url': 'https://images.unsplash.com/photo-1496440737103-cd596325d314',
      'title': 'Хотын өглөө',
      'category': 'Хот',
      'likes': 102,
    },
    {
      'url': 'https://images.unsplash.com/photo-1494959764136-6be9eb3c261e',
      'title': 'Аз жаргалтай өдөр',
      'category': 'Гэр бүл',
      'likes': 223,
    },
  ];

  late final List<double> _cardHeights = List<double>.generate(
    demoImages.length,
    (index) => 230 + ((index % 4) * 18),
  );

  List<Map<String, dynamic>> getFilteredImages() {
    if (selectedCategory == 'Бүгд') return demoImages;
    return demoImages
        .where((img) => img['category'] == selectedCategory)
        .toList();
  }

  double _heightForImage(Map<String, dynamic> image) {
    final index = demoImages.indexOf(image);
    if (index == -1) return 240;
    return _cardHeights[index];
  }

  Widget _glassContainer({required Widget child}) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: palette.frostedPanel(radius: 18),
      child: child,
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final titleColor = palette.onGradient;
    final filteredImages = getFilteredImages();
    final responsive = context.responsive;
    final contentPadding =
        responsive.spacing(responsive.isSmallPhone ? 12 : 16);
    final categoryHeight = responsive.scale(60, minFactor: 0.9, maxFactor: 1.0);
    final topContentInset = ModernAppBar.contentTopInset(
      context,
      extra: responsive.spacing(10),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: const ModernAppBar(
        title: Text('Галерей'),
      ),
      body: DynamicPageBackground(
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 980),
              child: CustomScrollView(
                key: const PageStorageKey('gallery_scroll'),
                slivers: [
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        responsive.spacing(10),
                        topContentInset,
                        responsive.spacing(10),
                        responsive.spacing(10),
                      ),
                      child: const PageIntroCard(
                        eyebrow: 'Portfolio',
                        title: 'Browse the studio gallery',
                        subtitle:
                            'Explore portrait work, family sessions, artistic edits, and atmosphere shots in one curated feed.',
                        icon: Icons.auto_awesome_rounded,
                        highlights: [
                          'Curated collections',
                          'Editorial presentation',
                          'Mobile-friendly browsing',
                        ],
                      ),
                    ),
                  ),
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(
                        responsive.spacing(10),
                        0,
                        responsive.spacing(10),
                        responsive.spacing(8),
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 8),
                        decoration: palette.frostedPanel(radius: 22),
                        child: SizedBox(
                          height: categoryHeight,
                          child: ListView.builder(
                            scrollDirection: Axis.horizontal,
                            itemCount: categories.length,
                            itemBuilder: (context, index) {
                              final category = categories[index];
                              final isSelected = category == selectedCategory;

                              return Padding(
                                padding:
                                    const EdgeInsets.symmetric(horizontal: 6),
                                child: ChoiceChip(
                                  label: Text(category),
                                  selected: isSelected,
                                  showCheckmark: false,
                                  selectedColor: palette.primary,
                                  backgroundColor: palette.panel.withValues(
                                    alpha: 0.10,
                                  ),
                                  labelStyle: TextStyle(
                                    color:
                                        isSelected ? Colors.white : titleColor,
                                    fontWeight: isSelected
                                        ? FontWeight.w700
                                        : FontWeight.w500,
                                  ),
                                  side: BorderSide(
                                    color: isSelected
                                        ? palette.primary
                                        : palette.frostedBorder,
                                  ),
                                  onSelected: (_) {
                                    setState(() {
                                      selectedCategory = category;
                                    });
                                  },
                                ),
                              );
                            },
                          ),
                        ),
                      ),
                    ),
                  ),
                  SliverPadding(
                    padding: EdgeInsets.fromLTRB(
                      contentPadding,
                      responsive.spacing(8),
                      contentPadding,
                      responsive.spacing(110),
                    ),
                    sliver: SliverGrid(
                      gridDelegate: SliverGridDelegateWithMaxCrossAxisExtent(
                        maxCrossAxisExtent: responsive.isSmallPhone ? 240 : 280,
                        mainAxisSpacing: responsive.spacing(14),
                        crossAxisSpacing: responsive.spacing(14),
                        childAspectRatio: responsive.isSmallPhone ? 0.70 : 0.73,
                      ),
                      delegate: SliverChildBuilderDelegate(
                        (context, index) {
                          final image = filteredImages[index];

                          return GestureDetector(
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => ImageDetailPage(image: image),
                                ),
                              );
                            },
                            child: _glassContainer(
                              child: ClipRRect(
                                borderRadius: palette.cardRadius(16),
                                child: Stack(
                                  fit: StackFit.expand,
                                  children: [
                                    CachedNetworkImage(
                                      imageUrl: image['url'] as String,
                                      fit: BoxFit.cover,
                                      height: _heightForImage(image),
                                      placeholder: (context, url) => Container(
                                        color: Colors.grey.shade300,
                                        child: const Center(
                                          child: CircularProgressIndicator(),
                                        ),
                                      ),
                                      errorWidget: (context, url, error) =>
                                          const Center(
                                        child: Icon(
                                          Icons.error,
                                          color: Colors.red,
                                        ),
                                      ),
                                    ),
                                    Positioned(
                                      bottom: 0,
                                      left: 0,
                                      right: 0,
                                      child: Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          gradient: LinearGradient(
                                            colors: [
                                              Colors.black
                                                  .withValues(alpha: 0.74),
                                              Colors.transparent,
                                            ],
                                            begin: Alignment.bottomCenter,
                                            end: Alignment.topCenter,
                                          ),
                                        ),
                                        child: Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              image['title'] as String,
                                              style: const TextStyle(
                                                color: Colors.white,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 2),
                                            Row(
                                              children: [
                                                Expanded(
                                                  child: Text(
                                                    image['category'] as String,
                                                    style: const TextStyle(
                                                      color: Colors.white70,
                                                      fontSize: 12,
                                                    ),
                                                    maxLines: 1,
                                                    overflow:
                                                        TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                const Icon(
                                                  Icons.favorite,
                                                  color: Colors.red,
                                                  size: 14,
                                                ),
                                                const SizedBox(width: 4),
                                                Text(
                                                  image['likes'].toString(),
                                                  style: const TextStyle(
                                                    color: Colors.white,
                                                    fontSize: 12,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          );
                        },
                        childCount: filteredImages.length,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class ImageDetailPage extends StatelessWidget {
  final Map<String, dynamic> image;

  const ImageDetailPage({
    super.key,
    required this.image,
  });

  @override
  Widget build(BuildContext context) {
    final responsive = context.responsive;

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        elevation: 0,
        title: Text(
          image['title'] as String,
          style: const TextStyle(color: Colors.white),
        ),
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Stack(
        children: [
          Center(
            child: InteractiveViewer(
              minScale: 0.5,
              maxScale: 4,
              child: CachedNetworkImage(
                imageUrl: image['url'] as String,
                fit: BoxFit.contain,
                placeholder: (context, url) => const Center(
                  child: CircularProgressIndicator(),
                ),
                errorWidget: (context, url, error) => const Center(
                  child: Icon(
                    Icons.error,
                    color: Colors.red,
                    size: 40,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: responsive.spacing(24),
            child: Container(
              padding: EdgeInsets.all(responsive.spacing(14)),
              decoration: BoxDecoration(
                color: Colors.black.withValues(alpha: 0.45),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: Colors.white.withValues(alpha: 0.15),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    image['title'] as String,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: responsive.scale(18, maxFactor: 1.05),
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  SizedBox(height: responsive.spacing(6)),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        image['category'] as String,
                        style: TextStyle(
                          color: Colors.white70,
                          fontSize: responsive.scale(14, maxFactor: 1.04),
                        ),
                      ),
                      Row(
                        children: [
                          const Icon(
                            Icons.favorite,
                            color: Colors.red,
                            size: 16,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            image['likes'].toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
