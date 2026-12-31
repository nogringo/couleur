import 'package:dostr_string_color/dostr_string_color.dart';
import 'package:material_ui/material_ui.dart';

/// The banner of a profile, or a plain tint of the color of its pubkey.
class ProfileBanner extends StatelessWidget {
  const ProfileBanner({super.key, required this.pubkey, required this.url});

  final String pubkey;
  final String? url;

  @override
  Widget build(BuildContext context) {
    final url = this.url;
    final placeholder = ColoredBox(
      color: ColorScheme.fromSeed(
        seedColor: Color(StringColor.fromHex(pubkey).argb),
        brightness: Theme.of(context).brightness,
      ).primaryContainer,
    );

    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: 100,
        width: double.infinity,
        child: url == null
            ? placeholder
            : Image.network(
                url,
                fit: BoxFit.cover,
                frameBuilder: (context, child, frame, _) =>
                    frame == null ? placeholder : child,
                errorBuilder: (context, _, _) => placeholder,
              ),
      ),
    );
  }
}
