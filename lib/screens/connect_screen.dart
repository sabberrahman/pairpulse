import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/pair_provider.dart';

class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key});

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PairProvider>();
    final me = provider.appUser;
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFF7EFE4), Color(0xFFE4E4D8), Color(0xFFF7F1E8)],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      'Connect your pair',
                      style: GoogleFonts.fraunces(
                        fontSize: 34,
                        color: const Color(0xFF201913),
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: provider.signOut,
                    icon: const Icon(Icons.logout_rounded),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                'Share your code if you are inviting someone in, or enter a code to connect right now.',
                style: textTheme.bodyLarge?.copyWith(height: 1.45),
              ),
              if (provider.isAnonymousSession) ...[
                const SizedBox(height: 14),
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE7F0EB),
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: const Color(0xFFB9D1C5)),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.lock_person_rounded,
                        color: Color(0xFF265847),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'Private device session active. You joined without Google and can connect directly with a couple code.',
                          style: textTheme.bodyMedium?.copyWith(height: 1.35),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Your invite code',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Send this to your partner so they can join your pair instantly.',
                        style: textTheme.bodyMedium?.copyWith(height: 1.45),
                      ),
                      const SizedBox(height: 18),
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 20,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFF0E4D7),
                          borderRadius: BorderRadius.circular(24),
                        ),
                        child: SelectableText(
                          me?.partnerCode.isNotEmpty == true
                              ? me!.partnerCode
                              : 'Loading...',
                          textAlign: TextAlign.center,
                          style: GoogleFonts.ibmPlexMono(
                            fontSize: 28,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 5,
                            color: const Color(0xFF201913),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      Wrap(
                        spacing: 10,
                        runSpacing: 10,
                        children: [
                          OutlinedButton.icon(
                            onPressed: me?.partnerCode.isNotEmpty == true
                                ? () async {
                                    await Clipboard.setData(
                                      ClipboardData(text: me!.partnerCode),
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(
                                        context,
                                      ).showSnackBar(
                                        const SnackBar(
                                          content: Text('Couple code copied'),
                                        ),
                                      );
                                    }
                                  }
                                : null,
                            icon: const Icon(Icons.copy_rounded),
                            label: const Text('Copy code'),
                          ),
                          FilledButton.icon(
                            onPressed: provider.isBusy
                                ? null
                                : () async {
                                    final newCode = await provider
                                        .regeneratePartnerCode();
                                    if (!context.mounted || newCode == null) {
                                      return;
                                    }
                                    ScaffoldMessenger.of(context).showSnackBar(
                                      SnackBar(
                                        content: Text(
                                          'New code generated: $newCode',
                                        ),
                                      ),
                                    );
                                  },
                            style: FilledButton.styleFrom(
                              backgroundColor: const Color(0xFFC76441),
                            ),
                            icon: const Icon(Icons.autorenew_rounded),
                            label: const Text('Refresh code'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Join with a couple code',
                        style: textTheme.titleLarge?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Paste the code your partner shared. This connects both of you into the same live feed.',
                        style: textTheme.bodyMedium?.copyWith(height: 1.45),
                      ),
                      const SizedBox(height: 16),
                      TextField(
                        controller: _codeController,
                        textCapitalization: TextCapitalization.characters,
                        decoration: const InputDecoration(
                          labelText: 'Couple code',
                          hintText: 'Example: AB12CD',
                        ),
                      ),
                      if (provider.error != null) ...[
                        const SizedBox(height: 12),
                        Text(
                          provider.error!,
                          style: textTheme.bodyMedium?.copyWith(
                            color: const Color(0xFFC76441),
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      SizedBox(
                        width: double.infinity,
                        child: FilledButton(
                          onPressed: provider.isBusy
                              ? null
                              : () {
                                  FocusScope.of(context).unfocus();
                                  provider.connectWithCode(
                                    _codeController.text,
                                  );
                                },
                          child: Text(
                            provider.isBusy ? 'Connecting...' : 'Connect now',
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
