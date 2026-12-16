import 'package:material_ui/material_ui.dart';

import '../../domain/entities/member_location.dart';

/// The card under the map that shows the member whose marker was tapped.
///
/// The map's own info window carries the name and city; this card repeats them
/// with the city as a separate line, because an info window is small on a phone.
class MemberMarker extends StatelessWidget {
  const MemberMarker({required this.member, super.key});

  final MemberLocation member;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        leading: CircleAvatar(
          backgroundColor: theme.colorScheme.primaryContainer,
          child: Icon(
            Icons.place_rounded,
            color: theme.colorScheme.onPrimaryContainer,
          ),
        ),
        title: Text(
          member.name,
          style: theme.textTheme.titleSmall?.copyWith(
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(member.city),
      ),
    );
  }
}
