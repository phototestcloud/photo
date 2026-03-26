import 'dart:ui';

import 'package:flutter/material.dart';

import 'app_palette.dart';
import 'booking_page.dart';
import 'brand_logo.dart';
import 'chat_page.dart';
import 'gallery.dart';
import 'photo_editor_page.dart';
import 'profile.dart';
import 'responsive.dart';

class MainLayout extends StatefulWidget {
  const MainLayout({super.key});

  @override
  State<MainLayout> createState() => _MainLayoutState();
}

class _MainLayoutState extends State<MainLayout> {
  int _index = 0;

  late final List<Widget> _pages = [
    const BookingPage(),
    const GalleryPage(),
    const ProfilePage(),
    const ChatPage(),
    const PhotoEditorPage(),
  ];

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final primary = Theme.of(context).colorScheme.primary;
    final responsive = context.responsive;
    final orientation = MediaQuery.orientationOf(context);
    final isCompactNav =
        orientation == Orientation.landscape || responsive.height < 620;
    final navRadius = palette.navRadius(28);
    final navHeight = responsive.scale(
      isCompactNav ? 56 : (responsive.isSmallPhone ? 62 : 72),
      minFactor: 0.88,
      maxFactor: 1.0,
    );
    final navPadding = responsive.spacing(
      isCompactNav ? 4 : (responsive.isSmallPhone ? 8 : 12),
    );
    final labelBehavior = isCompactNav
        ? NavigationDestinationLabelBehavior.alwaysHide
        : (responsive.isSmallPhone
            ? NavigationDestinationLabelBehavior.onlyShowSelected
            : NavigationDestinationLabelBehavior.alwaysShow);
    final brandPillHeight = responsive.scale(
      isCompactNav ? 34 : 38,
      minFactor: 0.9,
      maxFactor: 1.0,
    );

    return Scaffold(
      extendBody: true,
      body: IndexedStack(
        index: _index,
        children: _pages,
      ),
      bottomNavigationBar: SafeArea(
        minimum: EdgeInsets.fromLTRB(
          navPadding,
          responsive.spacing(8),
          navPadding,
          isCompactNav ? navPadding : navPadding + responsive.spacing(2),
        ),
        child: SizedBox(
          height: navHeight + (brandPillHeight * 0.8),
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.topCenter,
            children: [
              Positioned.fill(
                top: brandPillHeight * 0.42,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: navRadius,
                    boxShadow: [
                      BoxShadow(
                        color: palette.shadow.withValues(alpha: 0.78),
                        blurRadius: 28,
                        offset: const Offset(0, 16),
                      ),
                    ],
                  ),
                  child: ClipRRect(
                    borderRadius: navRadius,
                    child: BackdropFilter(
                      filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
                      child: Container(
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [
                              palette.panel.withValues(alpha: 0.97),
                              palette.panel.withValues(alpha: 0.88),
                            ],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: navRadius,
                          border: Border.all(
                            color: palette.line.withValues(alpha: 0.72),
                          ),
                        ),
                        child: Stack(
                          children: [
                            Positioned(
                              left: 18,
                              right: 18,
                              top: 0,
                              child: Container(
                                height: 1.5,
                                decoration: BoxDecoration(
                                  gradient: LinearGradient(
                                    colors: [
                                      Colors.transparent,
                                      primary.withValues(alpha: 0.34),
                                      Colors.transparent,
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            NavigationBar(
                              height: navHeight,
                              selectedIndex: _index,
                              backgroundColor: Colors.transparent,
                              indicatorColor: primary.withValues(alpha: 0.16),
                              animationDuration:
                                  const Duration(milliseconds: 420),
                              labelBehavior: labelBehavior,
                              onDestinationSelected: (i) =>
                                  setState(() => _index = i),
                              destinations: const [
                                NavigationDestination(
                                  icon: Icon(Icons.calendar_month_outlined),
                                  selectedIcon:
                                      Icon(Icons.calendar_month_rounded),
                                  label: 'Bookings',
                                ),
                                NavigationDestination(
                                  icon: Icon(Icons.photo_album_outlined),
                                  selectedIcon: Icon(Icons.photo_album),
                                  label: 'Gallery',
                                ),
                                NavigationDestination(
                                  icon: Icon(Icons.account_circle_outlined),
                                  selectedIcon: Icon(Icons.account_circle),
                                  label: 'Profile',
                                ),
                                NavigationDestination(
                                  icon: Icon(Icons.chat_bubble_outline),
                                  selectedIcon: Icon(Icons.chat_bubble),
                                  label: 'Chat',
                                ),
                                NavigationDestination(
                                  icon: Icon(Icons.edit_outlined),
                                  selectedIcon: Icon(Icons.edit),
                                  label: 'Edit',
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                top: 0,
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: responsive.spacing(isCompactNav ? 10 : 12),
                    vertical: responsive.spacing(isCompactNav ? 4 : 5),
                  ),
                  decoration: BoxDecoration(
                    color: palette.paper.withValues(alpha: 0.96),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: palette.line.withValues(alpha: 0.88),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: palette.shadow.withValues(alpha: 0.2),
                        blurRadius: 16,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BrandBadge(
                        size: brandPillHeight,
                        radius: brandPillHeight * 0.42,
                      ),
                      if (!isCompactNav) ...[
                        const SizedBox(width: 10),
                        Text(
                          'D Studio',
                          style: TextStyle(
                            color: palette.ink,
                            fontSize: responsive.scale(13, maxFactor: 1.0),
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.2,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
