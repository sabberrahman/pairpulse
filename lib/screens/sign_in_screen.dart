import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

import '../providers/pair_provider.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  bool _createAccount = false;
  bool _showEmailForm = false;

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _coupleNameController = TextEditingController();
  final TextEditingController _coupleCodeController = TextEditingController();

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _coupleNameController.dispose();
    _coupleCodeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<PairProvider>();
    final textTheme = Theme.of(context).textTheme;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFF7EFE4), Color(0xFFE6E3D6), Color(0xFFD6E6DA)],
          ),
        ),
        child: Stack(
          children: [
            const Positioned(
              top: -40,
              right: -10,
              child: _BackdropOrb(
                size: 180,
                colors: [Color(0x33C76441), Color(0x11C76441)],
              ),
            ),
            const Positioned(
              left: -40,
              top: 220,
              child: _BackdropOrb(
                size: 150,
                colors: [Color(0x3385B39F), Color(0x1185B39F)],
              ),
            ),
            SafeArea(
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
                children: [
                  Text(
                    'PAIRPULSE',
                    style: textTheme.labelLarge?.copyWith(
                      letterSpacing: 2.8,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'See the app first.\nJoin in seconds when it feels right.',
                    style: GoogleFonts.fraunces(
                      fontSize: 42,
                      height: 1.02,
                      color: const Color(0xFF201913),
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Preview the experience without signing in, continue with Google for a full account, or unlock a private device session with your couple code.',
                    style: textTheme.bodyLarge?.copyWith(height: 1.5),
                  ),
                  const SizedBox(height: 18),
                  const Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      _EntryPill(
                        icon: Icons.visibility_rounded,
                        label: 'Explore before sign-in',
                      ),
                      _EntryPill(
                        icon: Icons.lock_outline_rounded,
                        label: 'Private by default',
                      ),
                      _EntryPill(
                        icon: Icons.favorite_outline_rounded,
                        label: 'Built for two',
                      ),
                    ],
                  ),
                  const SizedBox(height: 24),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Choose your way in',
                            style: GoogleFonts.fraunces(
                              fontSize: 28,
                              color: const Color(0xFF201913),
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Text(
                            'Google keeps your account portable. Couple code skips Google entirely on this device.',
                            style: textTheme.bodyMedium?.copyWith(height: 1.45),
                          ),
                          if (provider.error != null) ...[
                            const SizedBox(height: 16),
                            _ErrorBanner(message: provider.error!),
                          ],
                          const SizedBox(height: 18),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton.icon(
                              onPressed: provider.isBusy
                                  ? null
                                  : provider.signInWithGoogle,
                              icon: const Icon(Icons.language_rounded),
                              label: Text(
                                provider.isBusy
                                    ? 'Opening Google...'
                                    : 'Continue with Google',
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          SizedBox(
                            width: double.infinity,
                            child: OutlinedButton.icon(
                              onPressed: provider.isBusy
                                  ? null
                                  : provider.enterGuestMode,
                              icon: const Icon(Icons.explore_outlined),
                              label: const Text('Explore the app first'),
                            ),
                          ),
                          const SizedBox(height: 18),
                          const _SectionDivider(label: 'Or use a couple code'),
                          const SizedBox(height: 18),
                          TextField(
                            controller: _coupleNameController,
                            textInputAction: TextInputAction.next,
                            decoration: const InputDecoration(
                              labelText: 'Your name',
                              hintText: 'What should your partner call you?',
                            ),
                          ),
                          const SizedBox(height: 12),
                          TextField(
                            controller: _coupleCodeController,
                            textCapitalization: TextCapitalization.characters,
                            textInputAction: TextInputAction.done,
                            decoration: const InputDecoration(
                              labelText: 'Couple code',
                              hintText: 'Example: AB12CD',
                            ),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            child: FilledButton(
                              onPressed: provider.isBusy
                                  ? null
                                  : () {
                                      FocusScope.of(context).unfocus();
                                      provider.signInWithCoupleCode(
                                        displayName: _coupleNameController.text,
                                        partnerCode: _coupleCodeController.text,
                                      );
                                    },
                              style: FilledButton.styleFrom(
                                backgroundColor: const Color(0xFFC76441),
                              ),
                              child: Text(
                                provider.isBusy
                                    ? 'Connecting...'
                                    : 'Join with couple code',
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            'No Google, no extra auth flow. Enter the shared code and step straight into your pair.',
                            style: textTheme.bodySmall?.copyWith(height: 1.45),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),
                  Card(
                    color: const Color(0xFFF0E4D7),
                    child: Padding(
                      padding: const EdgeInsets.all(20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Expanded(
                                child: Text(
                                  'Need email instead?',
                                  style: textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                              TextButton(
                                onPressed: provider.isBusy
                                    ? null
                                    : () => setState(
                                        () => _showEmailForm = !_showEmailForm,
                                      ),
                                child: Text(
                                  _showEmailForm ? 'Hide' : 'Use email',
                                ),
                              ),
                            ],
                          ),
                          AnimatedCrossFade(
                            duration: const Duration(milliseconds: 220),
                            crossFadeState: _showEmailForm
                                ? CrossFadeState.showSecond
                                : CrossFadeState.showFirst,
                            firstChild: Text(
                              'Email sign-in stays available as a fallback, but the main flow now prioritizes preview and couple-code entry.',
                              style: textTheme.bodyMedium?.copyWith(
                                height: 1.45,
                              ),
                            ),
                            secondChild: Column(
                              children: [
                                if (_createAccount) ...[
                                  TextField(
                                    controller: _nameController,
                                    textInputAction: TextInputAction.next,
                                    decoration: const InputDecoration(
                                      labelText: 'Display name',
                                      hintText: 'Your name in the app',
                                    ),
                                  ),
                                  const SizedBox(height: 12),
                                ],
                                TextField(
                                  controller: _emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  textInputAction: TextInputAction.next,
                                  decoration: const InputDecoration(
                                    labelText: 'Email',
                                    hintText: 'you@example.com',
                                  ),
                                ),
                                const SizedBox(height: 12),
                                TextField(
                                  controller: _passwordController,
                                  obscureText: true,
                                  textInputAction: TextInputAction.done,
                                  decoration: const InputDecoration(
                                    labelText: 'Password',
                                    hintText: 'At least 6 characters',
                                  ),
                                ),
                                const SizedBox(height: 14),
                                SizedBox(
                                  width: double.infinity,
                                  child: FilledButton(
                                    onPressed: provider.isBusy
                                        ? null
                                        : () {
                                            FocusScope.of(context).unfocus();
                                            if (_createAccount) {
                                              provider.signUpWithEmailPassword(
                                                email: _emailController.text,
                                                password:
                                                    _passwordController.text,
                                                displayName:
                                                    _nameController.text,
                                              );
                                            } else {
                                              provider.signInWithEmailPassword(
                                                email: _emailController.text,
                                                password:
                                                    _passwordController.text,
                                              );
                                            }
                                          },
                                    child: Text(
                                      provider.isBusy
                                          ? 'Please wait...'
                                          : (_createAccount
                                                ? 'Create account'
                                                : 'Sign in with email'),
                                    ),
                                  ),
                                ),
                                const SizedBox(height: 8),
                                TextButton(
                                  onPressed: provider.isBusy
                                      ? null
                                      : () => setState(
                                          () =>
                                              _createAccount = !_createAccount,
                                        ),
                                  child: Text(
                                    _createAccount
                                        ? 'Already have an account? Sign in'
                                        : 'Need a new account? Create one',
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BackdropOrb extends StatelessWidget {
  const _BackdropOrb({required this.size, required this.colors});

  final double size;
  final List<Color> colors;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: colors),
      ),
    );
  }
}

class _EntryPill extends StatelessWidget {
  const _EntryPill({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.78),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: const Color(0xFFD5C4B5)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 18, color: const Color(0xFF265847)),
          const SizedBox(width: 8),
          Text(label),
        ],
      ),
    );
  }
}

class _SectionDivider extends StatelessWidget {
  const _SectionDivider({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final dividerColor = Theme.of(context).dividerColor;
    return Row(
      children: [
        Expanded(child: Divider(color: dividerColor)),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Text(
            label,
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        ),
        Expanded(child: Divider(color: dividerColor)),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: const Color(0xFFFCE6DE),
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: const Color(0xFFE3A58E)),
      ),
      child: Row(
        children: [
          const Icon(Icons.error_outline_rounded, color: Color(0xFFC76441)),
          const SizedBox(width: 10),
          Expanded(child: Text(message)),
        ],
      ),
    );
  }
}
