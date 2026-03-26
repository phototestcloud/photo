import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'admin_chat_page.dart';
import 'app_palette.dart';
import 'dynamic_page_background.dart';
import 'modern_app_bar.dart';
import 'responsive.dart';
import 'security/security_service.dart';

class AdminPage extends StatelessWidget {
  const AdminPage({super.key});

  SupabaseClient get _supabase => Supabase.instance.client;

  Future<void> _signOut(BuildContext context) async {
    try {
      await FirebaseAuth.instance.signOut();
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Log off failed: $error')),
      );
    }
  }

  Future<void> _deleteUser(BuildContext context, String userId) async {
    try {
      await FirebaseFirestore.instance.collection('users').doc(userId).delete();
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Client removed from Firestore.')),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to remove client: $error')),
      );
    }
  }

  Future<void> _deleteBooking(BuildContext context, String bookingId) async {
    try {
      await FirebaseFirestore.instance
          .collection('bookings')
          .doc(bookingId)
          .delete();
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Booking removed.')),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to remove booking: $error')),
      );
    }
  }

  String _normalizePhotoType(String type) {
    switch (type) {
      case 'Wedding':
      case 'РҐСѓСЂРёРјС‹РЅ Р·СѓСЂР°Рі':
        return 'Wedding';
      case 'Family':
      case 'Р“СЌСЂ Р±ТЇР»РёР№РЅ Р·СѓСЂР°Рі':
        return 'Family';
      case 'Portrait':
      case 'РҐСѓРІСЊ С…ТЇРЅРёР№ Р·СѓСЂР°Рі':
        return 'Portrait';
      case 'Business':
      case 'Р‘РёР·РЅРµСЃ Р·СѓСЂР°Рі':
        return 'Business';
      case 'Birthday':
      case 'РўУ©СЂСЃУ©РЅ У©РґСЂРёР№РЅ Р·СѓСЂР°Рі':
        return 'Birthday';
      case 'Graduation':
      case 'РўУ©РіСЃУ©Р»С‚РёР№РЅ Р·СѓСЂР°Рі':
        return 'Graduation';
      default:
        return type.trim().isEmpty ? 'Unspecified' : type;
    }
  }

  IconData _getPhotoTypeIcon(String type) {
    switch (_normalizePhotoType(type)) {
      case 'Wedding':
        return Icons.favorite_rounded;
      case 'Family':
        return Icons.family_restroom_rounded;
      case 'Portrait':
        return Icons.person_rounded;
      case 'Business':
        return Icons.business_center_rounded;
      case 'Birthday':
        return Icons.cake_rounded;
      case 'Graduation':
        return Icons.school_rounded;
      default:
        return Icons.photo_camera_rounded;
    }
  }

  Future<void> uploadPhotoForUser(
    BuildContext context,
    String userId,
    String userName,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final picker = ImagePicker();
    var isLoadingVisible = false;

    try {
      final pickedFile = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
        maxWidth: 1920,
        maxHeight: 1920,
      );

      if (!context.mounted || pickedFile == null) {
        return;
      }

      showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (_) => const Center(child: CircularProgressIndicator()),
      );
      isLoadingVisible = true;

      final bytes = await pickedFile.readAsBytes();
      final fileName = '${userId}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      await _supabase.storage.from('user_photos').uploadBinary(
            fileName,
            bytes,
            fileOptions: const FileOptions(
              cacheControl: '3600',
              upsert: false,
            ),
          );

      final imageUrl = _supabase.storage.from('user_photos').getPublicUrl(
            fileName,
          );

      await FirebaseFirestore.instance.collection('user_photos').add({
        'userId': userId,
        'userName': userName,
        'imageUrl': imageUrl,
        'uploadedAt': FieldValue.serverTimestamp(),
        'uploadedBy': 'admin',
        'fileName': fileName,
      });

      if (!context.mounted) {
        return;
      }

      if (isLoadingVisible) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      messenger.showSnackBar(
        SnackBar(content: Text('Uploaded a photo for $userName.')),
      );
    } catch (error) {
      if (!context.mounted) {
        return;
      }

      if (isLoadingVisible) {
        Navigator.of(context, rootNavigator: true).pop();
      }
      messenger.showSnackBar(
        SnackBar(content: Text('Upload failed: $error')),
      );
    }
  }

  DateTime? _extractBookingDate(Map<String, dynamic> data) {
    if (data['createdAt'] case final Timestamp timestamp) {
      return timestamp.toDate();
    }
    if (data['createdAt'] case final DateTime dateTime) {
      return dateTime;
    }
    if (data['createdAt'] case final String value) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    if (data['bookedAt'] case final Timestamp timestamp) {
      return timestamp.toDate();
    }
    if (data['bookedAt'] case final DateTime dateTime) {
      return dateTime;
    }
    if (data['bookedAt'] case final String value) {
      final parsed = DateTime.tryParse(value);
      if (parsed != null) {
        return parsed;
      }
    }
    if (data['dateTime'] case final Timestamp timestamp) {
      return timestamp.toDate();
    }
    if (data['dateTime'] case final DateTime dateTime) {
      return dateTime;
    }
    if (data['dateTime'] case final String value) {
      return DateTime.tryParse(value);
    }
    return null;
  }

  DateTime? _latestBookingDateFromList(
    List<QueryDocumentSnapshot<Map<String, dynamic>>> bookings,
  ) {
    DateTime? latest;
    for (final booking in bookings) {
      final date = _extractBookingDate(booking.data());
      if (date == null) {
        continue;
      }

      if (latest == null || date.isAfter(latest)) {
        latest = date;
      }
    }
    return latest;
  }

  String _formatPrice(dynamic price) {
    if (price is int) {
      return price.toString();
    }
    if (price is double) {
      return price == price.roundToDouble()
          ? price.toInt().toString()
          : price.toStringAsFixed(2);
    }
    if (price is num) {
      return price.toString();
    }
    return '0';
  }

  Future<void> _openChatForUser(
    BuildContext context, {
    required String userId,
    required String userName,
  }) async {
    await Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => AdminChatPage(userId: userId, userName: userName),
      ),
    );
  }

  void _showBookingHistorySheet(
    BuildContext context,
    String userDisplay,
    List<QueryDocumentSnapshot<Map<String, dynamic>>> bookings,
  ) {
    final sortedBookings = [...bookings]..sort((a, b) {
        final first = _extractBookingDate(a.data()) ??
            DateTime.fromMillisecondsSinceEpoch(0);
        final second = _extractBookingDate(b.data()) ??
            DateTime.fromMillisecondsSinceEpoch(0);
        return second.compareTo(first);
      });

    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        final palette = AppPalette.of(sheetContext);
        final responsive = sheetContext.responsive;

        return SafeArea(
          top: false,
          child: Padding(
            padding: EdgeInsets.fromLTRB(
              responsive.spacing(12),
              responsive.spacing(12),
              responsive.spacing(12),
              responsive.spacing(12),
            ),
            child: Container(
              padding: const EdgeInsets.all(18),
              decoration: palette.frostedPanel(radius: 26),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    userDisplay,
                    style: TextStyle(
                      color: palette.ink,
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Booking history',
                    style: TextStyle(
                      color: palette.ink.withValues(alpha: 0.66),
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 16),
                  SizedBox(
                    height: MediaQuery.sizeOf(sheetContext).height * 0.6,
                    child: ListView.separated(
                      itemCount: sortedBookings.length,
                      separatorBuilder: (context, index) =>
                          const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final booking = sortedBookings[index];
                        final data = booking.data();
                        final date = _extractBookingDate(data);
                        final dateLabel = date == null
                            ? 'Unknown date'
                            : DateFormat('yyyy-MM-dd HH:mm').format(date);
                        final photoType = _normalizePhotoType(
                          (data['photoType'] ?? '').toString(),
                        );
                        final price = _formatPrice(data['price']);
                        final notes = (data['notes'] ?? '').toString().trim();

                        return _AdminEntryCard(
                          icon: _getPhotoTypeIcon(photoType),
                          title: photoType,
                          subtitle: '$dateLabel\n$price MNT',
                          actionBar: Wrap(
                            spacing: 8,
                            runSpacing: 8,
                            children: [
                              _ActionButton(
                                label: 'Delete',
                                icon: Icons.delete_outline_rounded,
                                tone: _ActionTone.danger,
                                onPressed: () async {
                                  Navigator.of(sheetContext).pop();
                                  await _deleteBooking(context, booking.id);
                                },
                              ),
                            ],
                          ),
                          footer: notes.isEmpty
                              ? null
                              : Text(
                                  notes,
                                  style: TextStyle(
                                    color: palette.ink.withValues(alpha: 0.72),
                                    fontSize: 13,
                                    height: 1.35,
                                  ),
                                ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverview(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final responsive = context.responsive;
        final spacing = responsive.spacing(12);
        final itemWidth = constraints.maxWidth >= 880
            ? (constraints.maxWidth - spacing * 2) / 3
            : constraints.maxWidth >= 580
                ? (constraints.maxWidth - spacing) / 2
                : constraints.maxWidth;

        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            SizedBox(
              width: itemWidth,
              child: _AdminMetricCard(
                title: 'Clients',
                subtitle: 'Visible client accounts',
                icon: Icons.groups_2_outlined,
                stream:
                    FirebaseFirestore.instance.collection('users').snapshots(),
                countBuilder: (docs) => docs
                    .where((doc) => (doc.data()['role'] ?? 'user') != 'admin')
                    .length,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _AdminMetricCard(
                title: 'Bookings',
                subtitle: 'Live booking records',
                icon: Icons.calendar_month_outlined,
                stream: FirebaseFirestore.instance
                    .collection('bookings')
                    .snapshots(),
                countBuilder: (docs) => docs.length,
              ),
            ),
            SizedBox(
              width: itemWidth,
              child: _AdminMetricCard(
                title: 'Delivered Photos',
                subtitle: 'Photos uploaded by admin',
                icon: Icons.cloud_done_outlined,
                stream: FirebaseFirestore.instance
                    .collection('user_photos')
                    .snapshots(),
                countBuilder: (docs) => docs
                    .where((doc) => doc.data()['uploadedBy'] == 'admin')
                    .length,
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildUsersList(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance.collection('users').snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _AdminSectionState.loading();
        }
        if (snapshot.hasError) {
          return const _AdminSectionState(
            message: 'Failed to load clients.',
          );
        }

        final docs = (snapshot.data?.docs ?? [])
            .where((doc) => (doc.data()['role'] ?? 'user') != 'admin')
            .toList()
          ..sort((a, b) {
            final left =
                ((a.data()['name'] ?? a.data()['email'] ?? a.id) as String)
                    .toLowerCase();
            final right =
                ((b.data()['name'] ?? b.data()['email'] ?? b.id) as String)
                    .toLowerCase();
            return left.compareTo(right);
          });

        if (docs.isEmpty) {
          return const _AdminSectionState(
            message: 'No client accounts yet.',
          );
        }

        final palette = AppPalette.of(context);

        return Column(
          children: docs.map((doc) {
            final data = doc.data();
            final userId = doc.id;
            final name =
                (data['name'] ?? data['email'] ?? 'Unnamed client').toString();
            final email = (data['email'] ?? 'No email on file').toString();
            final role = (data['role'] ?? 'user').toString();
            final shortenedId =
                userId.length > 10 ? '${userId.substring(0, 10)}...' : userId;

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: _AdminEntryCard(
                icon: Icons.person_outline_rounded,
                title: name,
                subtitle: '$email\nID: $shortenedId',
                eyebrow: role.toUpperCase(),
                actionBar: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ActionButton(
                      label: 'Upload Photo',
                      icon: Icons.add_a_photo_outlined,
                      onPressed: () =>
                          uploadPhotoForUser(context, userId, name),
                    ),
                    _ActionButton(
                      label: 'Open Chat',
                      icon: Icons.chat_bubble_outline_rounded,
                      onPressed: () => _openChatForUser(
                        context,
                        userId: userId,
                        userName: name,
                      ),
                    ),
                    _ActionButton(
                      label: 'Delete',
                      icon: Icons.delete_outline_rounded,
                      tone: _ActionTone.danger,
                      onPressed: () => _deleteUser(context, userId),
                    ),
                  ],
                ),
                footer: Text(
                  'Manage chat, deliver finished photos, or clean up unused records.',
                  style: TextStyle(
                    color: palette.ink.withValues(alpha: 0.68),
                    fontSize: 13,
                    height: 1.35,
                  ),
                ),
              ),
            );
          }).toList(),
        );
      },
    );
  }

  Widget _buildBookingsList(BuildContext context) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('bookings')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const _AdminSectionState.loading();
        }
        if (snapshot.hasError) {
          return const _AdminSectionState(
            message: 'Failed to load bookings.',
          );
        }

        final docs = snapshot.data?.docs ?? [];
        if (docs.isEmpty) {
          return const _AdminSectionState(
            message: 'No bookings yet.',
          );
        }

        final grouped =
            <String, List<QueryDocumentSnapshot<Map<String, dynamic>>>>{};
        for (final booking in docs) {
          final data = booking.data();
          final userId = (data['userId'] ?? 'unknown').toString();
          grouped.putIfAbsent(userId, () => []).add(booking);
        }

        final groupedEntries = grouped.entries.toList()
          ..sort((a, b) {
            final left = _latestBookingDateFromList(a.value) ??
                DateTime.fromMillisecondsSinceEpoch(0);
            final right = _latestBookingDateFromList(b.value) ??
                DateTime.fromMillisecondsSinceEpoch(0);
            return right.compareTo(left);
          });

        return Column(
          children: groupedEntries.map((entry) {
            final userId = entry.key;
            final bookings = entry.value;
            final latestBooking = bookings.first;
            final latestData = latestBooking.data();
            final photoType = _normalizePhotoType(
              (latestData['photoType'] ?? '').toString(),
            );
            final latestDate = _extractBookingDate(latestData);
            final latestDateLabel = latestDate == null
                ? 'Unknown date'
                : DateFormat('yyyy-MM-dd HH:mm').format(latestDate);
            final price = _formatPrice(latestData['price']);

            return Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: FutureBuilder<DocumentSnapshot<Map<String, dynamic>>>(
                future: FirebaseFirestore.instance
                    .collection('users')
                    .doc(userId)
                    .get(),
                builder: (context, userSnapshot) {
                  final userData = userSnapshot.data?.data();
                  final userName = userData?['name']?.toString() ??
                      userData?['email']?.toString() ??
                      userId;

                  return _AdminEntryCard(
                    icon: _getPhotoTypeIcon(photoType),
                    title: userName,
                    subtitle:
                        'Latest booking: $latestDateLabel\nType: $photoType\nPrice: $price MNT\nTotal bookings: ${bookings.length}',
                    actionBar: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _ActionButton(
                          label: 'History',
                          icon: Icons.history_rounded,
                          onPressed: () => _showBookingHistorySheet(
                            context,
                            userName,
                            bookings,
                          ),
                        ),
                        _ActionButton(
                          label: 'Open Chat',
                          icon: Icons.chat_bubble_outline_rounded,
                          onPressed: () => _openChatForUser(
                            context,
                            userId: userId,
                            userName: userName,
                          ),
                        ),
                        _ActionButton(
                          label: 'Delete Latest',
                          icon: Icons.delete_outline_rounded,
                          tone: _ActionTone.danger,
                          onPressed: () => _deleteBooking(
                            context,
                            latestBooking.id,
                          ),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          }).toList(),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<bool>(
      future: SecurityService.isCurrentUserAdmin(),
      builder: (context, snapshot) {
        final responsive = context.responsive;
        final topContentInset = ModernAppBar.contentTopInset(
          context,
          extra: responsive.spacing(8),
        );
        final horizontalPadding = responsive.spacing(
          responsive.isSmallPhone ? 12 : 16,
        );

        if (snapshot.connectionState != ConnectionState.done) {
          return const Scaffold(
            backgroundColor: Colors.transparent,
            body: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.data != true) {
          return const Scaffold(
            backgroundColor: Colors.transparent,
            extendBodyBehindAppBar: true,
            appBar: ModernAppBar(titleText: 'Studio Admin'),
            body: DynamicPageBackground(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(24),
                  child: _AdminSectionState(
                    message:
                        'Admin access is required. Check the Firebase claim and admin directory setup.',
                  ),
                ),
              ),
            ),
          );
        }

        return Scaffold(
          backgroundColor: Colors.transparent,
          extendBodyBehindAppBar: true,
          appBar: ModernAppBar(
            titleText: 'Studio Admin',
            actions: [
              IconButton(
                onPressed: () => _signOut(context),
                tooltip: 'Log Off',
                icon: const Icon(Icons.logout_rounded),
              ),
            ],
          ),
          body: DynamicPageBackground(
            child: SafeArea(
              top: false,
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1080),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(
                      horizontalPadding,
                      topContentInset,
                      horizontalPadding,
                      responsive.spacing(28),
                    ),
                    children: [
                      _AdminHeroCard(
                        onSignOut: () => _signOut(context),
                      ),
                      SizedBox(height: responsive.spacing(16)),
                      _buildOverview(context),
                      SizedBox(height: responsive.spacing(18)),
                      _AdminSectionCard(
                        title: 'Clients',
                        subtitle:
                            'Open conversations, upload finished photos, or remove stale client records.',
                        child: _buildUsersList(context),
                      ),
                      SizedBox(height: responsive.spacing(18)),
                      _AdminSectionCard(
                        title: 'Bookings',
                        subtitle:
                            'Track the latest request for each client and jump straight into their history.',
                        child: _buildBookingsList(context),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _AdminHeroCard extends StatelessWidget {
  const _AdminHeroCard({
    required this.onSignOut,
  });

  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final responsive = context.responsive;

    return Container(
      padding: EdgeInsets.all(responsive.spacing(20)),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            palette.panel.withValues(alpha: 0.96),
            palette.panel.withValues(alpha: 0.84),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: palette.panelRadius(30),
        border: Border.all(color: palette.line.withValues(alpha: 0.8)),
        boxShadow: [
          BoxShadow(
            color: palette.shadow.withValues(alpha: 0.7),
            blurRadius: 30,
            offset: const Offset(0, 16),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 54,
            height: 54,
            decoration: BoxDecoration(
              color: palette.primary.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(18),
            ),
            child: Icon(
              Icons.admin_panel_settings_outlined,
              color: palette.primary,
              size: 30,
            ),
          ),
          SizedBox(height: responsive.spacing(16)),
          Text(
            'Admin workspace',
            style: TextStyle(
              color: palette.ink,
              fontSize: responsive.scale(26, maxFactor: 1.08),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: responsive.spacing(8)),
          Text(
            'Review bookings, deliver edited photos, and reply to clients from the same updated UI as the rest of the app.',
            style: TextStyle(
              color: palette.ink.withValues(alpha: 0.7),
              fontSize: responsive.scale(15, maxFactor: 1.03),
              height: 1.4,
            ),
          ),
          SizedBox(height: responsive.spacing(16)),
          _ActionButton(
            label: 'Log Off',
            icon: Icons.logout_rounded,
            onPressed: onSignOut,
          ),
        ],
      ),
    );
  }
}

class _AdminMetricCard extends StatelessWidget {
  const _AdminMetricCard({
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.stream,
    required this.countBuilder,
  });

  final String title;
  final String subtitle;
  final IconData icon;
  final Stream<QuerySnapshot<Map<String, dynamic>>> stream;
  final int Function(List<QueryDocumentSnapshot<Map<String, dynamic>>> docs)
      countBuilder;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: stream,
      builder: (context, snapshot) {
        final docs = snapshot.data?.docs ?? const [];
        final count = snapshot.hasData ? countBuilder(docs) : null;

        return Container(
          padding: const EdgeInsets.all(18),
          decoration: palette.frostedPanel(radius: 22),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: palette.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: palette.ink.withValues(alpha: 0.64),
                        fontSize: 12,
                        height: 1.3,
                      ),
                    ),
                  ],
                ),
              ),
              snapshot.connectionState == ConnectionState.waiting
                  ? SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2.2,
                        color: palette.primary,
                      ),
                    )
                  : Text(
                      '${count ?? 0}',
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 28,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
            ],
          ),
        );
      },
    );
  }
}

class _AdminSectionCard extends StatelessWidget {
  const _AdminSectionCard({
    required this.title,
    required this.subtitle,
    required this.child,
  });

  final String title;
  final String subtitle;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final responsive = context.responsive;

    return Container(
      padding: EdgeInsets.all(responsive.spacing(18)),
      decoration: palette.frostedPanel(radius: 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: TextStyle(
              color: palette.ink,
              fontSize: responsive.scale(21, maxFactor: 1.04),
              fontWeight: FontWeight.w700,
            ),
          ),
          SizedBox(height: responsive.spacing(6)),
          Text(
            subtitle,
            style: TextStyle(
              color: palette.ink.withValues(alpha: 0.68),
              fontSize: responsive.scale(14, maxFactor: 1.02),
              height: 1.4,
            ),
          ),
          SizedBox(height: responsive.spacing(16)),
          child,
        ],
      ),
    );
  }
}

class _AdminEntryCard extends StatelessWidget {
  const _AdminEntryCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    this.eyebrow,
    this.actionBar,
    this.footer,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final String? eyebrow;
  final Widget? actionBar;
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: palette.panel.withValues(alpha: 0.76),
        borderRadius: palette.cardRadius(22),
        border: Border.all(color: palette.line.withValues(alpha: 0.74)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: palette.primary.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Icon(icon, color: palette.primary, size: 24),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (eyebrow != null) ...[
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: palette.primary.withValues(alpha: 0.10),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          eyebrow!,
                          style: TextStyle(
                            color: palette.primary,
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 0.3,
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                    ],
                    Text(
                      title,
                      style: TextStyle(
                        color: palette.ink,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      subtitle,
                      style: TextStyle(
                        color: palette.ink.withValues(alpha: 0.68),
                        fontSize: 14,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          if (footer != null) ...[
            const SizedBox(height: 12),
            footer!,
          ],
          if (actionBar != null) ...[
            const SizedBox(height: 14),
            actionBar!,
          ],
        ],
      ),
    );
  }
}

class _AdminSectionState extends StatelessWidget {
  const _AdminSectionState({
    required this.message,
  }) : isLoading = false;

  const _AdminSectionState.loading()
      : message = 'Loading...',
        isLoading = true;

  final String message;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: palette.panel.withValues(alpha: 0.62),
        borderRadius: palette.cardRadius(20),
        border: Border.all(color: palette.line.withValues(alpha: 0.7)),
      ),
      child: isLoading
          ? Center(
              child: CircularProgressIndicator(color: palette.primary),
            )
          : Text(
              message,
              textAlign: TextAlign.center,
              style: TextStyle(
                color: palette.ink.withValues(alpha: 0.74),
                fontSize: 15,
                height: 1.4,
              ),
            ),
    );
  }
}

enum _ActionTone {
  neutral,
  danger,
}

class _ActionButton extends StatelessWidget {
  const _ActionButton({
    required this.label,
    required this.icon,
    required this.onPressed,
    this.tone = _ActionTone.neutral,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final _ActionTone tone;

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final isDanger = tone == _ActionTone.danger;
    final foreground = isDanger ? const Color(0xFFB42318) : palette.ink;
    final background = isDanger
        ? const Color(0xFFFEE4E2)
        : palette.primary.withValues(alpha: 0.12);

    return FilledButton.tonalIcon(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: background,
        foregroundColor: foreground,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
        ),
      ),
      icon: Icon(icon, size: 18),
      label: Text(label),
    );
  }
}
