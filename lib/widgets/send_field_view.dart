import 'package:material_ui/material_ui.dart';
import 'package:couleur/controllers/auth_controller.dart';
import 'package:couleur/repository.dart';
import 'package:couleur/l10n/app_localizations.dart';
import 'package:couleur/widgets/bunker_approval_card.dart';

class SendFieldView extends StatelessWidget {
  const SendFieldView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ValueListenableBuilder(
            valueListenable: AuthController.to.approvalUrls,
            builder: (context, urls, _) => urls.isEmpty
                ? const SizedBox.shrink()
                : BunkerApprovalCard(url: urls.first),
          ),
          Row(
            children: [
              Expanded(
                child: TextField(
                  focusNode: Repository.to.sendFieldFocusNode,
                  controller: Repository.to.sendFieldController,
                  decoration: InputDecoration(
                    hintText: l10n?.message ?? 'Message',
                  ),
                  onSubmitted: (value) {
                    Repository.to.sendMessage();
                  },
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () {
                  Repository.to.sendMessage();
                },
                icon: const Icon(Icons.send),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
