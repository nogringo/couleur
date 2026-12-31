import 'package:couleur/models/metadata.dart';
import 'package:dostr_string_color/dostr_string_color.dart';
import 'package:material_ui/material_ui.dart';

/// The picture of a profile, or an initial on the color of its pubkey.
class ProfilePicture extends StatelessWidget {
  const ProfilePicture({
    super.key,
    required this.pubkey,
    required this.metadata,
    this.radius,
  });

  final String pubkey;
  final Metadata? metadata;
  final double? radius;

  String get _initial {
    final label = metadata?.name ?? metadata?.cleanNip05?.replaceFirst('@', '');
    final initial = label?.characters.firstOrNull;
    if (initial != null) return initial.toUpperCase();

    final digit = int.parse(pubkey[28], radix: 16);
    return String.fromCharCode('A'.codeUnitAt(0) + digit);
  }

  @override
  Widget build(BuildContext context) {
    final picture = metadata?.picture;
    final placeholder = _buildPlaceholder();

    return CircleAvatar(
      radius: radius,
      child: ClipOval(
        child: AspectRatio(
          aspectRatio: 1,
          child: picture == null
              ? placeholder
              : Image.network(
                  picture,
                  fit: BoxFit.cover,
                  frameBuilder: (context, child, frame, _) =>
                      frame == null ? placeholder : child,
                  errorBuilder: (context, _, _) => placeholder,
                ),
        ),
      ),
    );
  }

  Widget _buildPlaceholder() {
    final background = Color(StringColor.fromHex(pubkey).argb);

    return ColoredBox(
      color: background,
      child: LayoutBuilder(
        builder: (context, constraints) => Center(
          child: Text(
            _initial,
            style: TextStyle(
              color: switch (ThemeData.estimateBrightnessForColor(background)) {
                Brightness.dark => Colors.white,
                Brightness.light => Colors.black87,
              },
              fontWeight: FontWeight.bold,
              fontSize: constraints.maxHeight * 0.4,
            ),
          ),
        ),
      ),
    );
  }
}
