import 'package:cupertino_ui/cupertino_ui.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/theme_helper.dart';
import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/widgets/cupertino/cupertino_style_poster_card.dart';
import '../../../data/models/history_model.dart';
import '../../pages/cupertino/cupertino_style_history_details_page.dart';
import '../base/history_card_details.dart';

class CupertinoStyleHistoryCard extends StatelessWidget {
  final ServerModel server;
  final HistoryModel history;
  final bool showUser;
  final bool viewUserEnabled;
  final bool viewMediaEnabled;
  final ValueGetter<String>? currentPageTitle;

  const CupertinoStyleHistoryCard({
    super.key,
    required this.server,
    required this.history,
    this.showUser = true,
    this.viewUserEnabled = true,
    this.viewMediaEnabled = true,
    this.currentPageTitle,
  });

  @override
  Widget build(BuildContext context) {
    return SelectedCardBorder(
      selected: ListDetailLayout.isSelected(context, ('history', history.rowId, history.sessionKey)),
      color: CupertinoTheme.of(context).primaryColor,
      child: CupertinoStylePosterCard(
        mediaType: history.mediaType,
        uri: history.posterUri,
        details: HistoryCardDetails(
          history: history,
          iconColor: ThemeHelper.cupertinoCardIconColor,
          archivedIcon: const Icon(
            CupertinoIcons.archivebox_fill,
            color: ThemeHelper.cupertinoCardIconColor,
            size: 18,
          ),
          showUser: showUser,
        ),
        onTap: () => openDetail(
          context,
          builder: (context) => CupertinoStyleHistoryDetailsPage(
            server: server,
            history: history,
            viewUserEnabled: viewUserEnabled,
            viewMediaEnabled: viewMediaEnabled,
            previousPageTitle: currentPageTitle?.call(),
          ),
          selectionKey: ('history', history.rowId, history.sessionKey),
          fallbackRoute: (builder) => CupertinoPageRoute(builder: builder),
        ),
      ),
    );
  }
}
