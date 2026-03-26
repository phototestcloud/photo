import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import 'app_palette.dart';
import 'dynamic_page_background.dart';
import 'modern_app_bar.dart';
import 'page_intro_card.dart';
import 'responsive.dart';

class BookingPage extends StatefulWidget {
  const BookingPage({super.key});

  @override
  State<BookingPage> createState() => _BookingPageState();
}

class _BookingPageState extends State<BookingPage> {
  DateTime? selectedDate;
  TimeOfDay? selectedTime;
  String? selectedType;
  double? selectedPrice;
  String? selectedSlot;

  final List<String> allSlots = [
    '09:00',
    '10:00',
    '11:00',
    '12:00',
    '13:00',
    '14:00',
    '15:00',
    '16:00',
    '17:00',
    '18:00',
  ];

  final List<String> freeSlots = [];

  final List<Map<String, dynamic>> photoTypes = [
    {'name': 'Хуримын зураг', 'price': 150000, 'icon': Icons.favorite},
    {
      'name': 'Гэр бүлийн зураг',
      'price': 90000,
      'icon': Icons.family_restroom,
    },
    {'name': 'Хувь хүний зураг', 'price': 60000, 'icon': Icons.person},
    {'name': 'Бизнес зураг', 'price': 120000, 'icon': Icons.business_center},
  ];

  Future<void> loadFreeSlots(DateTime day) async {
    selectedSlot = null;
    selectedTime = null;
    freeSlots.clear();

    final snapshot = await FirebaseFirestore.instance
        .collection('bookings')
        .where(
          'dateTime',
          isGreaterThanOrEqualTo:
              DateTime(day.year, day.month, day.day).toIso8601String(),
        )
        .where(
          'dateTime',
          isLessThan:
              DateTime(day.year, day.month, day.day + 1).toIso8601String(),
        )
        .get();

    final booked = <String>[];
    for (final doc in snapshot.docs) {
      final dt = DateTime.parse(doc['dateTime']);
      booked.add('${dt.hour.toString().padLeft(2, '0')}:00');
    }

    for (final slot in allSlots) {
      if (!booked.contains(slot)) {
        freeSlots.add(slot);
      }
    }

    setState(() {});
  }

  Future<void> pickDate() async {
    final theme = Theme.of(context);
    final palette = AppPalette.of(context);
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 60)),
      builder: (context, child) => Theme(
        data: theme.copyWith(
          colorScheme: theme.colorScheme.copyWith(
            primary: palette.primary,
            onPrimary: Colors.white,
            surface: palette.panel,
            onSurface: palette.ink,
          ),
          dialogTheme: DialogThemeData(
            backgroundColor: palette.panel,
            surfaceTintColor: Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: palette.panelRadius(28),
              side: BorderSide(color: palette.line),
            ),
          ),
        ),
        child: child!,
      ),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
      await loadFreeSlots(picked);
    }
  }

  Future<void> submitBooking() async {
    if (selectedDate == null || selectedTime == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Өдөр болон цаг сонгоно уу.')),
      );
      return;
    }

    if (selectedType == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Зургийн төрөл сонгоно уу.')),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }

    final bookingDateTime = DateTime(
      selectedDate!.year,
      selectedDate!.month,
      selectedDate!.day,
      selectedTime!.hour,
      0,
    );

    await FirebaseFirestore.instance.collection('bookings').add({
      'userId': user.uid,
      'dateTime': bookingDateTime.toIso8601String(),
      'photoType': selectedType,
      'price': selectedPrice,
      'createdAt': Timestamp.now(),
    });

    if (!mounted) {
      return;
    }

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Амжилттай захиаллаа!'),
        backgroundColor: Colors.green,
      ),
    );

    setState(() {
      selectedDate = null;
      selectedSlot = null;
      selectedTime = null;
      selectedType = null;
      selectedPrice = null;
      freeSlots.clear();
    });
  }

  Widget glass({required Widget child, EdgeInsetsGeometry? padding}) {
    final palette = AppPalette.of(context);

    return Container(
      padding: padding ?? const EdgeInsets.all(18),
      decoration: palette.frostedPanel(radius: 18),
      child: child,
    );
  }

  Widget _interactivePill({
    required bool selected,
    required VoidCallback onTap,
    required Widget child,
  }) {
    final palette = AppPalette.of(context);

    return Material(
      color: Colors.transparent,
      child: InkWell(
        borderRadius: palette.controlRadius(14),
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: selected
                ? palette.primary.withValues(alpha: 0.18)
                : palette.panel.withValues(alpha: 0.10),
            borderRadius: palette.controlRadius(14),
            border: Border.all(
              color: selected
                  ? palette.primary.withValues(alpha: 0.50)
                  : palette.frostedBorder,
              width: selected ? 1.6 : 1,
            ),
          ),
          child: child,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final palette = AppPalette.of(context);
    final titleColor = palette.onGradient;
    final bodyColor = palette.onGradientMuted;
    final responsive = context.responsive;
    final sectionTitleSize = responsive.scale(19, maxFactor: 1.06);
    final bodyFontSize = responsive.scale(16, maxFactor: 1.04);
    final slotFontSize = responsive.scale(17, maxFactor: 1.04);
    final buttonFontSize = responsive.scale(18, maxFactor: 1.05);
    final horizontalPadding = responsive.spacing(
      responsive.isSmallPhone ? 12 : 16,
    );
    final sectionGap = responsive.spacing(18);
    final topContentInset = ModernAppBar.contentTopInset(
      context,
      extra: responsive.spacing(8),
    );

    return Scaffold(
      backgroundColor: Colors.transparent,
      extendBodyBehindAppBar: true,
      appBar: const ModernAppBar(
        title: Text('Цаг захиалга'),
      ),
      body: DynamicPageBackground(
        child: SafeArea(
          top: false,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  horizontalPadding,
                  topContentInset,
                  horizontalPadding,
                  responsive.spacing(110),
                ),
                child: Column(
                  children: [
                    const PageIntroCard(
                      eyebrow: 'Studio Booking',
                      title: 'Reserve your next session',
                      subtitle:
                          'Pick a free studio slot, choose the shoot type, and send your request in a few taps.',
                      icon: Icons.event_available_rounded,
                      highlights: [
                        'Live availability',
                        'Fast confirmation',
                        'Flexible session types',
                      ],
                    ),
                    SizedBox(height: sectionGap),
                    glass(
                      padding: EdgeInsets.all(responsive.spacing(18)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Өдөр сонгох',
                            style: TextStyle(
                              color: titleColor,
                              fontSize: sectionTitleSize,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: responsive.spacing(12)),
                          SizedBox(
                            width: responsive.isSmallPhone
                                ? double.infinity
                                : responsive.scale(180, maxFactor: 1.04),
                            child: ElevatedButton(
                              onPressed: pickDate,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.panel,
                                foregroundColor: palette.ink,
                              ),
                              child: Text(
                                'Календарь',
                                style: TextStyle(
                                  fontSize: bodyFontSize,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                          if (selectedDate != null) ...[
                            SizedBox(height: responsive.spacing(12)),
                            Text(
                              DateFormat('yyyy-MM-dd').format(selectedDate!),
                              style: TextStyle(
                                color: titleColor,
                                fontSize: slotFontSize,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    SizedBox(height: sectionGap),
                    if (selectedDate != null)
                      glass(
                        padding: EdgeInsets.all(responsive.spacing(18)),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Сул цагууд',
                              style: TextStyle(
                                color: titleColor,
                                fontSize: sectionTitleSize,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: responsive.spacing(14)),
                            if (freeSlots.isEmpty)
                              Center(
                                child: Padding(
                                  padding: EdgeInsets.symmetric(
                                    vertical: responsive.spacing(12),
                                  ),
                                  child: Text(
                                    'Сул цаг алга',
                                    style: TextStyle(
                                      color: bodyColor,
                                      fontSize: bodyFontSize,
                                    ),
                                  ),
                                ),
                              ),
                            Wrap(
                              spacing: responsive.spacing(12),
                              runSpacing: responsive.spacing(12),
                              children: freeSlots.map((slot) {
                                final isSelected = selectedSlot == slot;
                                return _interactivePill(
                                  selected: isSelected,
                                  onTap: () {
                                    setState(() {
                                      selectedSlot = slot;
                                      selectedTime = TimeOfDay(
                                        hour: int.parse(slot.split(':')[0]),
                                        minute: 0,
                                      );
                                    });
                                  },
                                  child: Text(
                                    slot,
                                    style: TextStyle(
                                      color: titleColor,
                                      fontSize: slotFontSize,
                                      fontWeight: FontWeight.w600,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                          ],
                        ),
                      ),
                    SizedBox(height: sectionGap),
                    glass(
                      padding: EdgeInsets.all(responsive.spacing(18)),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Зургийн төрөл',
                            style: TextStyle(
                              color: titleColor,
                              fontSize: sectionTitleSize,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          SizedBox(height: responsive.spacing(14)),
                          LayoutBuilder(
                            builder: (context, constraints) {
                              final typeLabelWidth = responsive.isSmallPhone
                                  ? constraints.maxWidth - 88
                                  : constraints.maxWidth * 0.62;

                              return Wrap(
                                spacing: responsive.spacing(12),
                                runSpacing: responsive.spacing(12),
                                children: photoTypes.map((type) {
                                  final isSelected =
                                      selectedType == type['name'];
                                  return _interactivePill(
                                    selected: isSelected,
                                    onTap: () {
                                      setState(() {
                                        selectedType = type['name'] as String;
                                        selectedPrice =
                                            (type['price'] as num).toDouble();
                                      });
                                    },
                                    child: Row(
                                      mainAxisSize: MainAxisSize.min,
                                      children: [
                                        Icon(
                                          type['icon'] as IconData,
                                          color: titleColor,
                                          size: responsive.scale(22),
                                        ),
                                        SizedBox(width: responsive.spacing(8)),
                                        ConstrainedBox(
                                          constraints: BoxConstraints(
                                            maxWidth: typeLabelWidth,
                                          ),
                                          child: Text(
                                            "${type['name']} (${type['price']}₮)",
                                            softWrap: true,
                                            style: TextStyle(
                                              color: titleColor,
                                              fontSize: bodyFontSize,
                                              fontWeight: FontWeight.w500,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
                        ],
                      ),
                    ),
                    SizedBox(height: responsive.spacing(26)),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: submitBooking,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: palette.primary,
                          foregroundColor: Colors.white,
                          padding: EdgeInsets.symmetric(
                            vertical: responsive.spacing(15),
                          ),
                        ),
                        child: Text(
                          'Захиалах',
                          style: TextStyle(
                            fontSize: buttonFontSize,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
