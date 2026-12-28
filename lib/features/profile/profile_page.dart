
import 'package:farmer/features/profile/util/profile_info_tile.dart';
import 'package:farmer/features/profile/util/settings_tile.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../core/constants/app_constants.dart';
import '../auth/presentation/auth_cubit.dart';

class ProfilePage extends StatelessWidget {
  const ProfilePage({super.key});

  static const Color _background = Color(0xFFF6F8F6);
  static const Color _green = Color(0xFF12B981);
  static const Color _ink = AppConstants.ink;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthCubit, AuthStateData>(
      builder: (context, state) {
        final user = state.user;
        final metadata = user?.userMetadata;

        final rawName = metadata?['display_name']?.toString() ??
            metadata?['full_name']?.toString() ??
            metadata?['name']?.toString();

        final displayName = rawName?.trim().isNotEmpty == true
            ? rawName!.trim()
            : 'Farmer User';

        final email = user?.email ?? 'Not signed in';

        return SafeArea(
          child: Container(
            color: _background,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(22, 24, 22, 32),
              children: [
                _buildHeader(),
                const SizedBox(height: 26),

                _buildProfileCard(
                  name: displayName,
                  email: email,
                  isSignedIn: user != null,
                ),

                const SizedBox(height: 28),

                _buildSectionTitle('Account information'),
                const SizedBox(height: 14),

                ProfileInfoTile(
                  icon: Icons.person_outline_rounded,
                  title: 'Full name',
                  value: displayName,
                ),
                const SizedBox(height: 12),

                ProfileInfoTile(
                  icon: Icons.email_outlined,
                  title: 'Email address',
                  value: email,
                ),
                const SizedBox(height: 12),

                ProfileInfoTile(
                  icon: Icons.verified_user_outlined,
                  title: 'Account status',
                  value: user == null ? 'Signed out' : 'Authenticated',
                  valueColor: user == null ? Colors.grey : _green,
                ),

                const SizedBox(height: 28),

                _buildSectionTitle('Account settings'),
                const SizedBox(height: 14),

                SettingsTile(
                  icon: Icons.lock_outline_rounded,
                  title: 'Privacy & security',
                  subtitle: 'Your account and personal information',
                  onTap: () => _showComingSoon(context),
                ),

                const SizedBox(height: 12),

                SettingsTile(
                  icon: Icons.help_outline_rounded,
                  title: 'Help & support',
                  subtitle: 'Get help using Farmer',
                  onTap: () => _showComingSoon(context),
                ),

                const SizedBox(height: 28),

                _buildLogoutButton(context, user != null),

                const SizedBox(height: 20),

                const Center(
                  child: Text(
                    'Farmer • Smart Agriculture',
                    style: TextStyle(
                      color: Colors.black45,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'My Profile',
          style: TextStyle(
            fontSize: 29,
            fontWeight: FontWeight.bold,
            color: _ink,
          ),
        ),
        SizedBox(height: 6),
        Text(
          'Manage your personal information and account.',
          style: TextStyle(
            fontSize: 14,
            color: Colors.black54,
          ),
        ),
      ],
    );
  }

  Widget _buildProfileCard({
    required String name,
    required String email,
    required bool isSignedIn,
  }) {
    final initial = name.trim().isNotEmpty
        ? name.trim().substring(0, 1).toUpperCase()
        : 'F';

    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [Color(0xFF12B981), Color(0xFF07966B)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: _green.withValues(alpha: 0.20),
            blurRadius: 18,
            offset: const Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        children: [
          CircleAvatar(
            radius: 43,
            backgroundColor: Colors.white,
            child: Text(
              initial,
              style: const TextStyle(
                fontSize: 34,
                fontWeight: FontWeight.bold,
                color: _green,
              ),
            ),
          ),
          const SizedBox(height: 15),
          Text(
            name,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            email,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 13,
            ),
          ),
          const SizedBox(height: 15),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 13,
              vertical: 7,
            ),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  isSignedIn
                      ? Icons.check_circle_rounded
                      : Icons.info_outline_rounded,
                  size: 15,
                  color: Colors.white,
                ),
                const SizedBox(width: 6),
                Text(
                  isSignedIn ? 'Active account' : 'Not signed in',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Text(
      title,
      style: const TextStyle(
        color: _ink,
        fontSize: 18,
        fontWeight: FontWeight.bold,
      ),
    );
  }

  Widget _buildLogoutButton(BuildContext context, bool isSignedIn) {
    return SizedBox(
      height: 54,
      child: OutlinedButton.icon(
        onPressed: isSignedIn ? () => _confirmSignOut(context) : null,
        icon: const Icon(Icons.logout_rounded),
        label: const Text(
          'Log out',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        style: OutlinedButton.styleFrom(
          foregroundColor: const Color(0xFFD64545),
          side: BorderSide(
            color: const Color(0xFFD64545).withValues(alpha: 0.35),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
        ),
      ),
    );
  }

  Future<void> _confirmSignOut(BuildContext context) async {
    final shouldSignOut = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Log out?'),
        content: const Text(
          'Are you sure you want to sign out of your Farmer account?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFFD64545),
            ),
            child: const Text('Log out'),
          ),
        ],
      ),
    );

    if (shouldSignOut == true && context.mounted) {
      await context.read<AuthCubit>().signOut();
    }
  }

  void _showComingSoon(BuildContext context) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('This feature is coming soon.'),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }
}
