import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/activity_item.dart';

class ActivityCard extends StatelessWidget {
  const ActivityCard({super.key, required this.item, required this.isMine});

  final ActivityItem item;
  final bool isMine;

  @override
  Widget build(BuildContext context) {
    final (background, border, accent) = switch (item.type) {
      'prompt' => (
        const Color(0xFFE3F0EA),
        const Color(0xFFB9D1C5),
        const Color(0xFF265847),
      ),
      'system' => (
        const Color(0xFFF9E7DE),
        const Color(0xFFE8B9A6),
        const Color(0xFFC76441),
      ),
      'quick_reply' => (
        const Color(0xFFE9EBF9),
        const Color(0xFFC3C8E8),
        const Color(0xFF5C648F),
      ),
      _ => (
        isMine ? const Color(0xFFF0E4D7) : Colors.white,
        isMine ? const Color(0xFFDABBA3) : const Color(0xFFD7C6B8),
        const Color(0xFF201913),
      ),
    };

    return Align(
      alignment: isMine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 330),
        margin: const EdgeInsets.only(bottom: 10),
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(22),
            topRight: const Radius.circular(22),
            bottomLeft: Radius.circular(isMine ? 22 : 8),
            bottomRight: Radius.circular(isMine ? 8 : 22),
          ),
          border: Border.all(color: border),
          boxShadow: const [
            BoxShadow(
              blurRadius: 16,
              offset: Offset(0, 8),
              color: Color(0x0F201913),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: accent,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    item.senderName,
                    style: Theme.of(context).textTheme.labelLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text(
              item.message,
              style: Theme.of(
                context,
              ).textTheme.bodyMedium?.copyWith(height: 1.4),
            ),
            const SizedBox(height: 10),
            Text(
              DateFormat.jm().format(item.createdAt),
              style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: const Color(0xFF6A5A50),
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
