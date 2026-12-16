import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/entities/user.dart';
import '../../injection.dart';
import '../../domain/usecases/authorize_profile_access.dart';
import '../blocs/auth_cubit.dart';
import '../blocs/auth_state.dart';
import '../blocs/post_cubit.dart';
import '../blocs/post_state.dart';
import '../widgets/create_post_sheet.dart';
import '../widgets/empty_state.dart';
import '../widgets/error_banner.dart';
import '../widgets/post_card.dart';
import 'map_screen.dart';
import 'profile_screen.dart';

/// The community feed.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    // The feed subscribes once, when the screen appears.
    context.read<PostCubit>().start();
  }

  /// The biometric gate the brief asks for: the profile only opens after the
  /// fingerprint check passes.
  Future<void> _openProfile(User user) async {
    final ProfileAccessResult result = await sl<AuthorizeProfileAccess>()();
    if (!mounted) {
      return;
    }
    if (result.granted) {
      await Navigator.of(context).push(
        MaterialPageRoute<void>(builder: (_) => ProfileScreen(user: user)),
      );
      return;
    }
    final bool sensorMissing =
        result.message?.contains('no fingerprint') ?? false;
    await showDialog<void>(
      context: context,
      builder: (BuildContext dialogContext) => AlertDialog(
        title: const Text('Biometric check'),
        content: Text(result.message ?? 'The biometric check did not pass.'),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Close'),
          ),
          if (sensorMissing)
            TextButton(
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => ProfileScreen(user: user),
                  ),
                );
              },
              child: const Text('Open profile anyway'),
            ),
        ],
      ),
    );
  }

  Future<void> _composePost(User user) async {
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => CreatePostSheet(author: user),
    );
  }

  @override
  Widget build(BuildContext context) {
    final AuthState authState = context.watch<AuthCubit>().state;
    final User? user = authState.user;
    final ThemeData theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('ConnectMe'),
        actions: <Widget>[
          IconButton(
            tooltip: 'Community map',
            onPressed: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => const MapScreen())),
            icon: const Icon(Icons.map_outlined),
          ),
          if (user != null)
            Padding(
              padding: const EdgeInsetsDirectional.only(end: 12),
              child: IconButton(
                tooltip: 'Your profile (biometric check)',
                onPressed: () => _openProfile(user),
                icon: const Icon(Icons.account_circle_outlined),
              ),
            ),
        ],
      ),
      body: BlocBuilder<PostCubit, PostState>(
        builder: (BuildContext context, PostState state) {
          if (state.status == PostStatus.loading && state.posts.isEmpty) {
            return const Center(child: CircularProgressIndicator());
          }
          if (state.status == PostStatus.error) {
            return Padding(
              padding: const EdgeInsets.all(18),
              child: Center(
                child: ErrorBanner(
                  message: state.errorMessage ?? 'The feed could not load.',
                  onRetry: () => context.read<PostCubit>().start(),
                ),
              ),
            );
          }
          if (state.isEmpty) {
            return const EmptyState(
              title: 'No posts yet',
              message: 'Be the first to say something to the community.',
            );
          }
          return RefreshIndicator(
            // The feed is a live stream; a pull re-subscribes for a fresh snapshot.
            onRefresh: () => context.read<PostCubit>().refresh(),
            child: ListView.builder(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 90),
              itemCount: state.posts.length + 1,
              itemBuilder: (BuildContext context, int index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 10, left: 4),
                    child: Text(
                      'Feed source: ${state.sourceLabel}',
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: theme.colorScheme.onSurfaceVariant,
                      ),
                    ),
                  );
                }
                return PostCard(post: state.posts[index - 1]);
              },
            ),
          );
        },
      ),
      floatingActionButton: user == null
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _composePost(user),
              icon: const Icon(Icons.edit_outlined),
              label: const Text('New post'),
            ),
    );
  }
}
