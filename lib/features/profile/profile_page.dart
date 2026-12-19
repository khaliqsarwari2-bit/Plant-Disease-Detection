import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../auth/presentation/auth_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  @override
  Widget build(BuildContext context) => BlocBuilder<AuthCubit, AuthStateData>(
        builder: (context, state) {
          final user = state.user;
          final email = user?.email ?? 'Not signed in';
          final displayName = user?.userMetadata?['display_name']?.toString();
          return SafeArea(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(24, 30, 24, 24),
              children: [
                const Text('My Profile',
                    style: TextStyle(
                        fontSize: 33,
                        fontWeight: FontWeight.bold,
                        color: AppConstants.ink)),
                const SizedBox(height: 42),
                const Center(
                    child: CircleAvatar(
                        radius: 76,
                        backgroundColor: Colors.white,
                        child: Icon(Icons.person_outline,
                            size: 76, color: AppConstants.ink))),
                const SizedBox(height: 30),
                const Text('Name',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _ProfileValue(
                    icon: Icons.account_circle,
                    value: (displayName == null || displayName.isEmpty)
                        ? 'FarmAssist User'
                        : displayName),
                const SizedBox(height: 22),
                const Text('Email',
                    style:
                        TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                _ProfileValue(icon: Icons.mail_outline, value: email),
                const SizedBox(height: 36),
                Center(
                  child: SizedBox(
                    width: 230,
                    child: FilledButton(
                      onPressed:
                          user == null ? null : () => _confirmSignOut(context),
                      style: FilledButton.styleFrom(
                          backgroundColor: const Color(0xFFFFD400),
                          foregroundColor: AppConstants.ink,
                          padding: const EdgeInsets.symmetric(vertical: 16)),
                      child: const Text('LOG OUT',
                          style: TextStyle(fontWeight: FontWeight.bold)),
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      );

  Future<void> _confirmSignOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text('Are you sure you want to sign out of FarmAssist?'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Cancel')),
          FilledButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Log out')),
        ],
      ),
    );
    if (shouldSignOut == true && context.mounted) {
      await context.read<AuthCubit>().signOut();
    }
  }
}

class _ProfileValue extends StatelessWidget {
  final IconData icon;
  final String value;
  const _ProfileValue({required this.icon, required this.value});

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 20),
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(40)),
        child: Row(children: [
          Icon(icon, size: 29),
          const SizedBox(width: 16),
          Expanded(
              child: Text(value,
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.w600)))
        ]),
      );
}
