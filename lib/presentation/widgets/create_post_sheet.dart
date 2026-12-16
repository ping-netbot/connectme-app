import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../core/utils/validators.dart';
import '../../domain/entities/user.dart';
import '../blocs/post_cubit.dart';
import '../blocs/post_state.dart';
import 'app_text_field.dart';
import 'primary_button.dart';

/// The form the floating action button opens.
///
/// It closes only when the post actually reached the data source, so a failed
/// write never looks like a successful one.
class CreatePostSheet extends StatefulWidget {
  const CreatePostSheet({required this.author, super.key});

  final User author;

  @override
  State<CreatePostSheet> createState() => _CreatePostSheetState();
}

class _CreatePostSheetState extends State<CreatePostSheet> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _publish() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      return;
    }
    final bool saved = await context.read<PostCubit>().publish(
      author: widget.author,
      content: _controller.text,
    );
    if (!mounted) {
      return;
    }
    if (saved) {
      Navigator.of(context).pop(true);
      return;
    }
    final String? message = context.read<PostCubit>().state.errorMessage;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message ?? 'The post could not be published.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.only(
        left: 18,
        right: 18,
        top: 18,
        bottom: MediaQuery.viewInsetsOf(context).bottom + 18,
      ),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: <Widget>[
            Text(
              'New post',
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              'Sharing as ${widget.author.fullName}',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 14),
            AppTextField(
              controller: _controller,
              label: 'What is happening in your community?',
              maxLines: 4,
              textInputAction: TextInputAction.newline,
              validator: Validators.postContent,
            ),
            const SizedBox(height: 16),
            BlocBuilder<PostCubit, PostState>(
              builder: (BuildContext context, PostState state) {
                return PrimaryButton(
                  label: 'Publish',
                  icon: Icons.send_rounded,
                  isBusy: state.isPublishing,
                  onPressed: _publish,
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
