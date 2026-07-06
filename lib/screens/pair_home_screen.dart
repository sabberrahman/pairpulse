import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../core/constants/app_constants.dart';
import '../providers/pair_provider.dart';
import '../widgets/activity_card.dart';

class PairHomeScreen extends StatefulWidget {
  const PairHomeScreen({super.key});

  @override
  State<PairHomeScreen> createState() => _PairHomeScreenState();
}

class _PairHomeScreenState extends State<PairHomeScreen> {
  final _messageController = TextEditingController();

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PairProvider>();
    final me = provider.appUser;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: provider.sendManualPrompt,
        backgroundColor: const Color(0xFFC76441),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.notifications_active_rounded),
        label: const Text('Send prompt'),
      ),
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFF244B40), Color(0xFF3A6957), Color(0xFFF7F1E8)],
            stops: [0, 0.34, 0.34],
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
                        Expanded(
                          child: Text(
                            'PairPulse',
                            style: GoogleFonts.fraunces(
                              fontSize: 34,
                              color: Colors.white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        IconButton(
                          onPressed: () =>
                              _openSettingsSheet(context, provider),
                          icon: const Icon(
                            Icons.tune_rounded,
                            color: Colors.white,
                          ),
                        ),
                        IconButton(
                          onPressed: provider.signOut,
                          icon: const Icon(
                            Icons.logout_rounded,
                            color: Colors.white,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'A shared pulse for fast updates, soft check-ins, and fewer missed moments.',
                      style: textTheme.bodyMedium?.copyWith(
                        color: Colors.white.withValues(alpha: 0.84),
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(28),
                        border: Border.all(color: Colors.white24),
                      ),
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: Colors.white.withValues(alpha: 0.14),
                                  borderRadius: BorderRadius.circular(16),
                                ),
                                child: const Icon(
                                  Icons.favorite_rounded,
                                  color: Colors.white,
                                ),
                              ),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      'Connected and live',
                                      style: textTheme.titleMedium?.copyWith(
                                        color: Colors.white,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      'Prompt every ${provider.settings.promptMinutes} minutes',
                                      style: textTheme.bodyMedium?.copyWith(
                                        color: Colors.white.withValues(
                                          alpha: 0.86,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 16),
                          Row(
                            children: [
                              Expanded(
                                child: _StatTile(
                                  label: 'You',
                                  value: me?.displayName.isNotEmpty == true
                                      ? me!.displayName
                                      : 'Partner',
                                ),
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: _StatTile(
                                  label: 'Quick replies',
                                  value:
                                      '${provider.settings.quickReplies.length}',
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 12),
                          Align(
                            alignment: Alignment.centerLeft,
                            child: TextButton(
                              onPressed: provider.disconnectPartner,
                              child: const Text(
                                'Disconnect pair',
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                          ),
                        ],
                      ),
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
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Padding(
                        padding: const EdgeInsets.fromLTRB(18, 18, 18, 8),
                        child: Text(
                          'Quick replies',
                          style: textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                      SizedBox(
                        height: 48,
                        child: ListView.separated(
                          padding: const EdgeInsets.symmetric(horizontal: 18),
                          scrollDirection: Axis.horizontal,
                          itemCount: provider.settings.quickReplies.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 8),
                          itemBuilder: (context, index) {
                            final reply = provider.settings.quickReplies[index];
                            return ActionChip(
                              label: Text(reply),
                              onPressed: () => provider.sendQuickReply(reply),
                            );
                          },
                        ),
                      ),
                      const SizedBox(height: 12),
                      Expanded(
                        child: provider.activity.isEmpty
                            ? Center(
                                child: Padding(
                                  padding: const EdgeInsets.all(28),
                                  child: Column(
                                    mainAxisSize: MainAxisSize.min,
                                    children: [
                                      Container(
                                        width: 72,
                                        height: 72,
                                        decoration: BoxDecoration(
                                          color: const Color(0xFFE7F0EB),
                                          borderRadius: BorderRadius.circular(
                                            24,
                                          ),
                                        ),
                                        child: const Icon(
                                          Icons.chat_bubble_outline_rounded,
                                          size: 34,
                                          color: Color(0xFF265847),
                                        ),
                                      ),
                                      const SizedBox(height: 16),
                                      Text(
                                        'No activity yet',
                                        style: GoogleFonts.fraunces(
                                          fontSize: 28,
                                          color: const Color(0xFF201913),
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      const SizedBox(height: 10),
                                      Text(
                                        'Send the first update or trigger a prompt to start the shared rhythm.',
                                        textAlign: TextAlign.center,
                                        style: textTheme.bodyMedium?.copyWith(
                                          height: 1.45,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              )
                            : ListView.builder(
                                reverse: true,
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  0,
                                  18,
                                  12,
                                ),
                                itemCount: provider.activity.length,
                                itemBuilder: (context, index) {
                                  final item = provider.activity[index];
                                  final isMine = item.senderId == me?.uid;
                                  return ActivityCard(
                                    item: item,
                                    isMine: isMine,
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
                          child: Row(
                            children: [
                              Expanded(
                                child: TextField(
                                  controller: _messageController,
                                  minLines: 1,
                                  maxLines: 4,
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Tell your partner what you are doing...',
                                  ),
                                ),
                              ),
                              const SizedBox(width: 8),
                              IconButton.filled(
                                onPressed: () async {
                                  await provider.sendCustomUpdate(
                                    _messageController.text,
                                  );
                                  _messageController.clear();
                                },
                                style: IconButton.styleFrom(
                                  backgroundColor: const Color(0xFF265847),
                                  foregroundColor: Colors.white,
                                ),
                                icon: const Icon(Icons.send_rounded),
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

  Future<void> _openSettingsSheet(
    BuildContext context,
    PairProvider provider,
  ) async {
    final promptController = TextEditingController(
      text: provider.settings.promptText,
    );
    var promptMinutes = provider.settings.promptMinutes;
    final quickControllers = List.generate(
      5,
      (index) => TextEditingController(
        text: index < provider.settings.quickReplies.length
            ? provider.settings.quickReplies[index]
            : '',
      ),
    );

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (context) {
        final textTheme = Theme.of(context).textTheme;
        return Padding(
          padding: EdgeInsets.only(
            left: 18,
            right: 18,
            top: 8,
            bottom: MediaQuery.of(context).viewInsets.bottom + 18,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      'Prompt settings',
                      style: GoogleFonts.fraunces(
                        fontSize: 30,
                        color: const Color(0xFF201913),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Tune how often the app checks in and which one-tap replies appear for both of you.',
                      style: textTheme.bodyMedium?.copyWith(height: 1.45),
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: promptController,
                      decoration: const InputDecoration(
                        labelText: 'Prompt text',
                        hintText: 'What are you doing right now?',
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      'Prompt cadence: every $promptMinutes minutes',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    Slider(
                      min: AppConstants.minPromptMinutes.toDouble(),
                      max: AppConstants.maxPromptMinutes.toDouble(),
                      divisions:
                          ((AppConstants.maxPromptMinutes -
                                      AppConstants.minPromptMinutes) ~/
                                  15)
                              .clamp(1, 100),
                      value: promptMinutes.toDouble(),
                      label: '$promptMinutes min',
                      activeColor: const Color(0xFF265847),
                      inactiveColor: const Color(0xFFD5C4B5),
                      onChanged: (value) {
                        final rounded = (value / 15).round() * 15;
                        setModalState(
                          () => promptMinutes = rounded.clamp(
                            AppConstants.minPromptMinutes,
                            AppConstants.maxPromptMinutes,
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Quick replies',
                      style: textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final controller in quickControllers) ...[
                      TextField(
                        controller: controller,
                        decoration: const InputDecoration(
                          hintText: 'Type a quick reply',
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    SizedBox(
                      width: double.infinity,
                      child: FilledButton(
                        onPressed: () async {
                          await provider.saveSettings(
                            promptText: promptController.text,
                            promptMinutes: promptMinutes,
                            quickReplies: quickControllers
                                .map((it) => it.text)
                                .toList(),
                          );
                          if (context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                        child: const Text('Save settings'),
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );

    promptController.dispose();
    for (final controller in quickControllers) {
      controller.dispose();
    }
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.white.withValues(alpha: 0.76),
            ),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.titleMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
