import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/user.dart';
import '../../injection.dart';
import '../blocs/auth_cubit.dart';
import '../blocs/profile_cubit.dart';
import '../blocs/profile_state.dart';
import '../widgets/error_banner.dart';
import '../widgets/profile_avatar.dart';

/// The signed-in member's profile, with the device facts the brief asks for.
///
/// It is only reachable through the biometric gate on the home screen.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({required this.user, super.key});

  final User user;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProfileCubit>(
      create: (_) => sl<ProfileCubit>()..load(user),
      child: const _ProfileView(),
    );
  }
}

class _ProfileView extends StatelessWidget {
  const _ProfileView();

  Future<void> _changePhoto(BuildContext context) async {
    final ProfileCubit cubit = context.read<ProfileCubit>();
    final bool saved = await cubit.changePhoto();
    if (!context.mounted) {
      return;
    }
    final String? error = cubit.state.errorMessage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          saved ? 'Profile photo updated' : error ?? 'No photo was chosen',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: const Text('Profile'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Sign out',
            onPressed: () => context.read<AuthCubit>().signOut(),
            icon: const Icon(Icons.logout_rounded),
          ),
        ],
      ),
      body: BlocBuilder<ProfileCubit, ProfileState>(
        builder: (BuildContext context, ProfileState state) {
          final User? user = state.user;
          if (state.status == ProfileStatus.loading || user == null) {
            return const Center(child: CircularProgressIndicator());
          }
          return ListView(
            padding: const EdgeInsets.all(18),
            children: <Widget>[
              Center(
                child: Stack(
                  alignment: Alignment.bottomRight,
                  children: <Widget>[
                    ProfileAvatar(
                      name: user.fullName,
                      photoBase64: user.photoBase64,
                      radius: 52,
                    ),
                    if (state.isUpdatingPhoto)
                      const Positioned.fill(
                        child: Center(child: CircularProgressIndicator()),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              Center(
                child: Text(
                  user.fullName,
                  style: theme.textTheme.titleLarge?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
              Center(
                child: Text(
                  user.email,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Center(
                child: OutlinedButton.icon(
                  onPressed: state.isUpdatingPhoto
                      ? null
                      : () => _changePhoto(context),
                  icon: const Icon(Icons.photo_library_outlined),
                  label: const Text('Change profile photo'),
                ),
              ),
              const SizedBox(height: 22),
              if (state.errorMessage != null) ...<Widget>[
                ErrorBanner(message: state.errorMessage!),
                const SizedBox(height: 16),
              ],
              Text(
                'This device',
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              Card(
                child: Column(
                  children: <Widget>[
                    ListTile(
                      leading: const Icon(Icons.phone_android_rounded),
                      title: const Text('Device model'),
                      subtitle: Text(state.device?.model ?? 'Unknown'),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.memory_rounded),
                      title: const Text('Operating system'),
                      subtitle: Text(
                        '${state.device?.operatingSystem ?? ''} '
                                '${state.device?.osVersion ?? ''}'
                            .trim(),
                      ),
                    ),
                    const Divider(height: 1),
                    ListTile(
                      leading: const Icon(Icons.fingerprint_rounded),
                      title: const Text('Biometrics'),
                      subtitle: Text(
                        (state.device?.biometricsAvailable ?? false)
                            ? 'Available on this device'
                            : 'Not set up on this device',
                      ),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
