import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/widgets/material/material_style_poster_card.dart';
import '../../../data/models/history_model.dart';
import '../../pages/material/material_style_history_details_page.dart';
import '../base/history_card_details.dart';

class MaterialStyleHistoryCard extends StatelessWidget {
  final ServerModel server;
  final HistoryModel history;
  final bool showUser;
  final bool viewUserEnabled;
  final bool viewMediaEnabled;

  const MaterialStyleHistoryCard({
    super.key,
    required this.server,
    required this.history,
    this.showUser = true,
    this.viewUserEnabled = true,
    this.viewMediaEnabled = true,
  });

  @override
  Widget build(BuildContext context) {
    return SelectedCardBorder(
      selected: ListDetailLayout.isSelected(context, ('history', history.rowId, history.sessionKey)),
      color: Theme.of(context).colorScheme.primary,
      child: MaterialStylePosterCard(
        mediaType: history.mediaType,
        uri: history.posterUri,
        details: HistoryCardDetails(
          history: history,
          iconColor: Theme.of(context).colorScheme.onSurface,
          archivedIcon: FaIcon(
            FontAwesomeIcons.boxArchive,
            color: Theme.of(context).colorScheme.onSurface,
            size: 15,
          ),
          showUser: showUser,
        ),
        onTap: () => openDetail(
          context,
          builder: (context) => MaterialStyleHistoryDetailsPage(
            server: server,
            history: history,
            viewUserEnabled: viewUserEnabled,
            viewMediaEnabled: viewMediaEnabled,
          ),
          selectionKey: ('history', history.rowId, history.sessionKey),
          fallbackRoute: (builder) => MaterialPageRoute(builder: builder),
        ),
      ),
    );
  }
}
