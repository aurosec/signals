import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../controllers/auth_controller.dart';

class SocialLoginButtons extends ConsumerWidget {
  final bool isLoading;

  const SocialLoginButtons({required this.isLoading, super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      children: [
        SizedBox(
          width: double.infinity,
          height: 48,
          child: OutlinedButton.icon(
            onPressed: isLoading
                ? null
                : () => ref
                    .read(authControllerProvider.notifier)
                    .signInWithGoogle(),
            icon: const Icon(Icons.g_mobiledata, size: 24),
            label: const Text('Continuar con Google'),
          ),
        ),
      ],
    );
  }
}
