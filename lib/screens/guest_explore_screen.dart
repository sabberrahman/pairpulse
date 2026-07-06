import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../models/activity_item.dart';
import '../providers/pair_provider.dart';
import '../widgets/activity_card.dart';

class GuestExploreScreen extends StatefulWidget {
  const GuestExploreScreen({super.key});

  @override
  State<GuestExploreScreen> createState() => _GuestExploreScreenState();
}

class _GuestExploreScreenState extends State<GuestExploreScreen> {
  final TextEditingController _controller = TextEditingController();

  final List<ActivityItem> _demoFeed = [
    ActivityItem(
      id: '1',
      senderId: 'system',
      senderName: 'PairPulse',
      message: 'What are you doing right now?',
      type: 'prompt',
      createdAt: DateTime.now().subtract(const Duration(minutes: 5)),
    ),
    ActivityItem(
      id: '2',
      senderId: 'partner',
      senderName: 'Alex',
      message: 'Shipping the mobile polish now. I will ping you after QA.',
      type: 'update',
      createdAt: DateTime.now().subtract(const Duration(minutes: 3)),
    ),
    ActivityItem(
      id: '3',
      senderId: 'me',
      senderName: 'You',
      message: 'Reviewing the partner-code flow and checking notifications.',
      type: 'quick_reply',
      createdAt: DateTime.now().subtract(const Duration(minutes: 1)),
    ),
  ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.read<PairProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF244B40), Color(0xFF3B6A57), Color(0xFFF7F1E8)],
            stops: [0, 0.32, 0.32],
          ),
        ),
        child: SafeArea(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 8,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.12),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: const Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.visibility_rounded,
                                size: 16,
                                color: Colors.white,
                              ),
                              SizedBox(width: 8),
                              Text(
                                'Preview mode',
                                style: TextStyle(color: Colors.white),
                              ),
                            ],
                          ),
                        ),
                        const Spacer(),
                        TextButton(
                          onPressed: provider.exitGuestMode,
                          child: const Text(
                            'Back to entry',
                            style: TextStyle(color: Colors.white),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    Text(
                      'You can explore the core flow before creating anything.',
                      style: GoogleFonts.fraunces(
                        fontSize: 34,
                        height: 1.06,
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'See prompts, quick replies, the conversation rhythm, and the overall feel. When you are ready, go back and join with Google or a couple code.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.84),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        _PreviewChip('Quick prompts'),
                        _PreviewChip('Reply presets'),
                        _PreviewChip('Shared activity feed'),
                      ],
                    ),
                  ],
                ),
              ),
              Expanded(
                child: Container(
                  decoration: const BoxDecoration(
                    color: Color(0xFFF7F1E8),
                    borderRadius: BorderRadius.vertical(
                      top: Radius.circular(32),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        margin: const EdgeInsets.fromLTRB(18, 18, 18, 12),
                        padding: const EdgeInsets.all(18),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(26),
                          border: Border.all(color: const Color(0xFFD5C4B5)),
                        ),
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              width: 46,
                              height: 46,
                              decoration: BoxDecoration(
                                color: const Color(0xFFE3F0EA),
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(
                                Icons.favorite_outline_rounded,
                                color: Color(0xFF265847),
                              ),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    'What this preview shows',
                                    style: textTheme.titleMedium?.copyWith(
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    'A realistic sample of the live pair feed. Sending is disabled here, but the UI is otherwise the same core experience.',
                                    style: textTheme.bodyMedium?.copyWith(
                                      height: 1.45,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      SizedBox(
                        height: 48,
                        child: ListView(
                          scrollDirection: Axis.horizontal,
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          children: const [
                            _ReplyChip('Working on tasks'),
                            SizedBox(width: 8),
                            _ReplyChip('Taking a break'),
                            SizedBox(width: 8),
                            _ReplyChip('On a call'),
                            SizedBox(width: 8),
                            _ReplyChip('Outside'),
                          ],
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: ListView.builder(
                          reverse: true,
                          padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                          itemCount: _demoFeed.length,
                          itemBuilder: (context, index) {
                            final item = _demoFeed[index];
                            return ActivityCard(
                              item: item,
                              isMine: item.senderId == 'me',
                            );
                          },
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.fromLTRB(18, 14, 18, 18),
                        decoration: const BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.vertical(
                            top: Radius.circular(30),
                          ),
                        ),
                        child: SafeArea(
                          top: false,
                          child: Column(
                            children: [
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      controller: _controller,
                                      enabled: false,
                                      decoration: const InputDecoration(
                                        hintText:
                                            'Preview only. Real sending unlocks after sign-in.',
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 8),
                                  IconButton.filled(
                                    onPressed: null,
                                    icon: const Icon(Icons.send_rounded),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton(
                                      onPressed: provider.exitGuestMode,
                                      child: const Text('Use couple code'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: FilledButton(
                                      onPressed: provider.exitGuestMode,
                                      child: const Text('Continue with Google'),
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
            ],
          ),
        ),
      ),
    );
  }
}

class _PreviewChip extends StatelessWidget {
  const _PreviewChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(text, style: const TextStyle(color: Colors.white)),
    );
  }
}

class _ReplyChip extends StatelessWidget {
  const _ReplyChip(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return ActionChip(onPressed: null, label: Text(text));
  }
}
