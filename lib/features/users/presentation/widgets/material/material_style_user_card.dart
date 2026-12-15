import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/helpers/palette_helper.dart';
import '../../../../../core/widgets/material/material_style_card.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/user_model.dart';
import '../../../data/models/user_table_model.dart';
import '../../pages/material/material_style_user_details_page.dart';
import 'material_style_user_icon.dart';

Map<String, Color?> backgroundColorCache = {};

class MaterialStyleUserCard extends StatefulWidget {
  final ServerModel server;
  final UserTableModel user;
  final Widget details;
  final bool fetchUser;

  const MaterialStyleUserCard({
    super.key,
    required this.server,
    required this.user,
    required this.details,
    this.fetchUser = false,
  });

  @override
  State<MaterialStyleUserCard> createState() => _MaterialStyleUserCardState();
}

class _MaterialStyleUserCardState extends State<MaterialStyleUserCard> {
  late Future getColorFuture;
  late bool hasNetworkImage;

  @override
  void initState() {
    super.initState();
    hasNetworkImage = widget.user.userThumb != null ? widget.user.userThumb!.startsWith('http') : false;
    getColorFuture = getDominantColor(widget.user.userThumb);
  }

  @override
  Widget build(BuildContext context) {
    final user = UserModel(
      userId: widget.user.userId,
      friendlyName: widget.user.friendlyName,
      userThumb: widget.user.userThumb,
      isActive: widget.user.isActive,
      isArchived: widget.user.isArchived,
      lastSeen: widget.user.lastSeen,
      username: widget.user.username,
      email: widget.user.email,
    );

    return FutureBuilder(
      future: getColorFuture,
      builder: (context, snapshot) {
        // Load in cached color if it's cached to prevent the transition
        Color? color = backgroundColorCache['${widget.user.userId}:${widget.user.friendlyName}'];

        if (snapshot.connectionState == ConnectionState.done && snapshot.data != null) {
          backgroundColorCache['${widget.user.userId}:${widget.user.friendlyName}'] = snapshot.data as Color;
          color = snapshot.data as Color;
        }

        return SelectedCardBorder(
          selected: ListDetailLayout.isSelected(context, ('user', widget.user.userId)),
          color: Theme.of(context).colorScheme.primary,
          child: MaterialStyleCard(
            child: SizedBox(
              height: MediaQuery.of(context).textScaler.scale(1) > 1
                  ? 100 * MediaQuery.of(context).textScaler.scale(1)
                  : 100,
              child: BlocBuilder<SettingsBloc, SettingsState>(
                builder: (context, state) {
                  state as SettingsSuccess;

                  return Stack(
                    children: [
                      if (!state.appSettings.disableImageBackgrounds)
                        AnimatedSwitcher(
                          duration: const Duration(milliseconds: 400),
                          child: Container(
                            color: color != null
                                ? Color.alphaBlend(
                                    Colors.black.withValues(alpha: 0.6),
                                    color,
                                  )
                                : null,
                          ),
                        ),
                      Padding(
                        padding: const EdgeInsets.all(8.0),
                        child: Row(
                          children: [
                            MaterialStyleUserIcon(user: user),
                            const Gap(8),
                            Expanded(
                              child: widget.details,
                            ),
                          ],
                        ),
                      ),
                      Material(
                        color: Colors.transparent,
                        child: InkWell(
                          onTap: () {
                            openDetail(
                              context,
                              builder: (context) => MaterialStyleUserDetailsPage(
                                server: widget.server,
                                user: user,
                                backgroundColor: color,
                                fetchUser: widget.fetchUser,
                              ),
                              selectionKey: ('user', widget.user.userId),
                              fallbackRoute: (builder) => MaterialPageRoute(builder: builder),
                            );
                          },
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
          ),
        );
      },
    );
  }
}
