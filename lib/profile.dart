import 'package:cached_network_image/cached_network_image.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_palette.dart';
import 'dynamic_page_background.dart';
import 'modern_app_bar.dart';
import 'responsive.dart';
import 'theme_controller.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  bool _showAllBookings = false;

  Future<void> _signOut() async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Log off failed: $error')),
      );
    }
  }

  String _normalizePhotoType(String type) {
    switch (type) {
      case 'РҐСѓСЂРёРјС‹РЅ Р·СѓСЂР°Рі':
        return 'Хуримын зураг';
      case 'Р“СЌСЂ Р±ТЇР»РёР№РЅ Р·СѓСЂР°Рі':
        return 'Гэр бүлийн зураг';
      case 'РҐСѓРІСЊ С…ТЇРЅРёР№ Р·СѓСЂР°Рі':
        return 'Хувь хүний зураг';
      case 'Р‘РёР·РЅРµСЃ Р·СѓСЂР°Рі':
        return 'Бизнес зураг';
      case 'РўУ©СЂСЃУ©РЅ У©РґСЂРёР№РЅ Р·СѓСЂР°Рі':
        return 'Төрсөн өдрийн зураг';
      case 'РўУ©РіСЃУ©Р»С‚РёР№РЅ Р·СѓСЂР°Рі':
        return 'Төгсөлтийн зураг';
      default:
        return type;
    }
  }

  IconData _getPhotoTypeIcon(String type) {
    switch (type) {
      case 'Хуримын зураг':
        return Icons.favorite;
      case 'Гэр бүлийн зураг':
        return Icons.family_restroom;
      case 'Хувь хүний зураг':
        return Icons.person;
      case 'Бизнес зураг':
        return Icons.business_center;
      case 'Төрсөн өдрийн зураг':
        return Icons.cake;
      case 'Төгсөлтийн зураг':
        return Icons.school;
      default:
        return Icons.camera_alt;
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentUser = FirebaseAuth.instance.currentUser;
    final palette = AppPalette.of(context);
    final themeController = ThemeControllerScope.maybeOf(context);
    final topContentInset = ModernAppBar.contentTopInset(context);
    final headingStyle = TextStyle(
      color: palette.onGradient,
      fontSize: 20,
      fontWeight: FontWeight.bold,
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: ModernAppBar(
        actions: [
          IconButton(
            onPressed: _signOut,
            tooltip: 'Log Off',
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
        title: const Text('Профайл'),
      ),
      body: DynamicPageBackground(
        child: ListView(
          padding: EdgeInsets.fromLTRB(16, topContentInset, 16, 16),
          children: [
            Container(
              padding: const EdgeInsets.all(20),
              decoration: _glassDecoration(),
              child: Row(
                children: [
                  CircleAvatar(
                    radius: 35,
                    backgroundColor: palette.primary.withValues(alpha: 0.16),
                    child: Icon(
                      Icons.person,
                      size: 40,
                      color: palette.primaryDeep,
                    ),
                  ),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          currentUser?.email ?? 'Имэйл байхгүй',
                          style: TextStyle(
                            color: palette.ink,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'ID: ${currentUser?.uid.substring(0, 8)}...',
                          style: TextStyle(
                            color: palette.ink.withValues(alpha: 0.68),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: _signOut,
                style: OutlinedButton.styleFrom(
                  foregroundColor: palette.onGradient,
                  side: BorderSide(color: palette.line),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Log Off',
                  style: TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
            ),
            const SizedBox(height: 25),
            if (themeController != null) ...[
              Container(
                padding: const EdgeInsets.all(12),
                decoration: _glassDecoration(),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Харагдац',
                      style: headingStyle,
                    ),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      runSpacing: 10,
                      children: [
                        _themeChip(
                          label: 'Цайвар',
                          selected:
                              themeController.themeMode == ThemeMode.light,
                          onTap: () => themeController.updateThemeMode(
                            ThemeMode.light,
                          ),
                        ),
                        _themeChip(
                          label: 'Систем',
                          selected:
                              themeController.themeMode == ThemeMode.system,
                          onTap: () => themeController.updateThemeMode(
                            ThemeMode.system,
                          ),
                        ),
                        _themeChip(
                          label: 'Бараан',
                          selected: themeController.themeMode == ThemeMode.dark,
                          onTap: () => themeController.updateThemeMode(
                            ThemeMode.dark,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 25),
            ],
            Container(
              padding: const EdgeInsets.all(12),
              decoration: _glassDecoration(),
              child: Text(
                'Миний зургууд',
                style: headingStyle,
              ),
            ),
            const SizedBox(height: 15),
            if (currentUser != null) _buildUserPhotos(currentUser.uid),
            const SizedBox(height: 25),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: _glassDecoration(),
              child: Text(
                'Захиалгын түүх',
                style: headingStyle,
              ),
            ),
            const SizedBox(height: 15),
            if (currentUser != null) _buildBookingHistory(currentUser.uid),
          ],
        ),
      ),
    );
  }

  Widget _buildUserPhotos(String userId) {
    final responsive = context.responsive;

    debugPrint('Fetching photos for userId: $userId');

    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('user_photos')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        final palette = AppPalette.of(context);

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: CircularProgressIndicator(color: palette.primary),
            ),
          );
        }

        if (snapshot.hasError) {
          debugPrint('Error loading photos: ${snapshot.error}');
          return _emptyGlass('Алдаа гарлаа: ${snapshot.error}');
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          debugPrint('No photos found for user');
          return _emptyGlass('Таны зураг байхгүй байна');
        }

        final docs = snapshot.data!.docs;
        debugPrint('Found ${docs.length} photos');

        final crossAxisCount = responsive.adaptiveColumns(
          minTileWidth: responsive.isSmallPhone ? 150 : 180,
          maxColumns: 3,
        );

        return GridView.builder(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: crossAxisCount,
            crossAxisSpacing: responsive.spacing(12),
            mainAxisSpacing: responsive.spacing(12),
            childAspectRatio: responsive.isSmallPhone ? 0.94 : 1,
          ),
          itemCount: docs.length,
          itemBuilder: (context, index) {
            final data = docs[index].data() as Map<String, dynamic>;
            final imageUrl = data['imageUrl'] ?? '';
            final uploadedAt = (data['uploadedAt'] as Timestamp?)?.toDate();
            final uploadedBy = data['uploadedBy'] ?? 'unknown';

            debugPrint(
              'Photo $index: URL=$imageUrl, uploadedBy=$uploadedBy',
            );

            return GestureDetector(
              onTap: () {
                showDialog(
                  context: context,
                  builder: (context) => Dialog(
                    backgroundColor: Colors.transparent,
                    child: Stack(
                      children: [
                        Center(
                          child: CachedNetworkImage(
                            imageUrl: imageUrl,
                            fit: BoxFit.contain,
                            placeholder: (context, url) => const Center(
                              child: CircularProgressIndicator(
                                  color: Colors.white),
                            ),
                            errorWidget: (context, url, error) {
                              debugPrint('Error loading full image: $error');
                              return const Center(
                                child: Column(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    Icon(
                                      Icons.error,
                                      color: Colors.white,
                                      size: 50,
                                    ),
                                    SizedBox(height: 10),
                                    Text(
                                      'Зураг ачаалагдсангүй',
                                      style: TextStyle(color: Colors.white),
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
                        ),
                        Positioned(
                          top: 20,
                          right: 20,
                          child: IconButton(
                            icon: const Icon(
                              Icons.close,
                              color: Colors.white,
                              size: 30,
                            ),
                            onPressed: () => Navigator.pop(context),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
              child: Container(
                decoration: BoxDecoration(
                  color: palette.panel.withValues(alpha: 0.78),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(
                    color: palette.line.withValues(alpha: 0.88),
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      CachedNetworkImage(
                        imageUrl: imageUrl,
                        fit: BoxFit.cover,
                        placeholder: (context, url) => Container(
                          color: palette.panel.withValues(alpha: 0.72),
                          child: Center(
                            child: CircularProgressIndicator(
                              color: palette.primary,
                            ),
                          ),
                        ),
                        errorWidget: (context, url, error) {
                          debugPrint(
                            'Error loading thumbnail: $error, URL: $url',
                          );
                          return Container(
                            color: palette.panel.withValues(alpha: 0.72),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.broken_image,
                                  color: palette.primaryDeep,
                                  size: 40,
                                ),
                                const SizedBox(height: 8),
                                Text(
                                  'Алдаа',
                                  style: TextStyle(
                                    color: palette.ink.withValues(alpha: 0.72),
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                      Positioned(
                        bottom: 0,
                        left: 0,
                        right: 0,
                        child: Container(
                          padding: const EdgeInsets.all(8),
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withValues(alpha: 0.7),
                              ],
                            ),
                          ),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (uploadedAt != null)
                                Text(
                                  DateFormat('yyyy-MM-dd').format(uploadedAt),
                                  style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                  ),
                                  textAlign: TextAlign.center,
                                ),
                              if (uploadedBy == 'admin')
                                const SizedBox(height: 4),
                              if (uploadedBy == 'admin')
                                Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 8,
                                    vertical: 2,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.green.withValues(alpha: 0.8),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Text(
                                    'Админ',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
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
        );
      },
    );
  }

  Widget _buildBookingHistory(String userId) {
    return StreamBuilder<QuerySnapshot>(
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .where('userId', isEqualTo: userId)
          .snapshots(),
      builder: (context, snapshot) {
        final palette = AppPalette.of(context);

        if (snapshot.connectionState == ConnectionState.waiting) {
          return Center(
            child: Padding(
              padding: const EdgeInsets.all(30),
              child: CircularProgressIndicator(color: palette.primary),
            ),
          );
        }

        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
          return _emptyGlass('Таны захиалгын түүх хоосон байна');
        }

        final docs = snapshot.data!.docs;
        final sortedDocs = docs.toList()
          ..sort((a, b) {
            final aData = a.data() as Map<String, dynamic>;
            final bData = b.data() as Map<String, dynamic>;

            DateTime? aTime;
            DateTime? bTime;

            if (aData['createdAt'] is Timestamp) {
              aTime = (aData['createdAt'] as Timestamp).toDate();
            }
            if (bData['createdAt'] is Timestamp) {
              bTime = (bData['createdAt'] as Timestamp).toDate();
            }

            if (aTime == null || bTime == null) return 0;
            return bTime.compareTo(aTime);
          });

        final displayDocs =
            _showAllBookings ? sortedDocs : sortedDocs.take(1).toList();

        return Column(
          children: [
            ...displayDocs.map((doc) {
              final data = doc.data() as Map<String, dynamic>;
              final rawType = (data['photoType'] ?? 'Төрөлгүй').toString();
              final type = _normalizePhotoType(rawType);
              final price = data['price'] ?? 0;

              DateTime? date;
              if (data['dateTime'] is Timestamp) {
                date = (data['dateTime'] as Timestamp).toDate();
              } else if (data['dateTime'] is String) {
                date = DateTime.tryParse(data['dateTime']);
              } else if (data['createdAt'] is Timestamp) {
                date = (data['createdAt'] as Timestamp).toDate();
              }

              final formattedDate = date != null
                  ? DateFormat('yyyy-MM-dd HH:mm').format(date)
                  : 'Огноо алга';

              return _glassItem(
                icon: _getPhotoTypeIcon(type),
                title: type,
                subtitle: '$formattedDate\nҮнэ: $price₮',
              );
            }),
            if (sortedDocs.length > 1)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _showAllBookings = !_showAllBookings;
                    });
                  },
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 14,
                      horizontal: 20,
                    ),
                    decoration: _glassDecoration(),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          _showAllBookings
                              ? Icons.expand_less
                              : Icons.expand_more,
                          color: palette.onGradient,
                          size: 24,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          _showAllBookings
                              ? 'Хураах'
                              : 'Бүх түүхийг харах (${sortedDocs.length})',
                          style: TextStyle(
                            color: palette.onGradient,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        );
      },
    );
  }

  BoxDecoration _glassDecoration() {
    return AppPalette.of(context).frostedPanel(radius: 16);
  }

  Widget _themeChip({
    required String label,
    required bool selected,
    required VoidCallback onTap,
  }) {
    final palette = AppPalette.of(context);

    return InkWell(
      onTap: onTap,
      borderRadius: palette.controlRadius(14),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: selected
              ? palette.primary.withValues(alpha: 0.18)
              : palette.panel.withValues(alpha: 0.7),
          borderRadius: palette.controlRadius(14),
          border: Border.all(
            color: selected
                ? palette.primary.withValues(alpha: 0.44)
                : palette.line.withValues(alpha: 0.9),
          ),
        ),
        child: Text(
          label,
          style: TextStyle(
            color: selected ? palette.primaryDeep : palette.ink,
            fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ),
    );
  }

  Widget _glassItem({
    required IconData icon,
    required String title,
    required String subtitle,
  }) {
    final palette = AppPalette.of(context);

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: _glassDecoration(),
      child: ListTile(
        leading: CircleAvatar(
          radius: 30,
          backgroundColor: palette.primary.withValues(alpha: 0.14),
          child: Icon(icon, color: palette.onGradient, size: 28),
        ),
        title: Text(
          title,
          style: TextStyle(
            color: palette.onGradient,
            fontSize: 17,
            fontWeight: FontWeight.bold,
          ),
        ),
        subtitle: Text(
          subtitle,
          style: TextStyle(color: palette.onGradientMuted),
        ),
      ),
    );
  }

  Widget _emptyGlass(String text) {
    final palette = AppPalette.of(context);

    return Container(
      margin: const EdgeInsets.only(top: 20),
      padding: const EdgeInsets.all(25),
      decoration: _glassDecoration(),
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: TextStyle(color: palette.onGradientMuted, fontSize: 16),
      ),
    );
  }
}
