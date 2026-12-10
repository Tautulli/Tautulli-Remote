import 'package:easy_localization/easy_localization.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/pages/material/material_style_status_page.dart';
import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../core/widgets/material/material_style_scaffold_with_inner_drawer.dart';
import '../../../../../translations/locale_keys.g.dart';
import '../../bloc/announcements_bloc.dart';
import '../../widgets/material/material_style_announcement_card.dart';

class MaterialStyleAnnouncementsPage extends StatelessWidget {
  const MaterialStyleAnnouncementsPage({super.key});

  static const routeName = '/announcements';

  @override
  Widget build(BuildContext context) {
    return const MaterialStyleAnnouncementsView();
  }
}

class MaterialStyleAnnouncementsView extends StatefulWidget {
  const MaterialStyleAnnouncementsView({super.key});

  @override
  State<MaterialStyleAnnouncementsView> createState() => _MaterialStyleAnnouncementsViewState();
}

class _MaterialStyleAnnouncementsViewState extends State<MaterialStyleAnnouncementsView> {
  @override
  void initState() {
    super.initState();
    Future.delayed(const Duration(seconds: 2)).then(
      (_) {
        if (!mounted) return;
        final announcementsBloc = context.read<AnnouncementsBloc>();

        if (announcementsBloc.state is AnnouncementsSuccess) {
          final currentState = announcementsBloc.state as AnnouncementsSuccess;
          if (currentState.unread) {
            context.read<AnnouncementsBloc>().add(
              AnnouncementsMarkRead(),
            );
          }
        }
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    context.locale; // Re-run translations in place on a language change.
    return MaterialStyleScaffoldWithInnerDrawer(
      title: const Text(LocaleKeys.announcements_title).tr(),
      body: BlocBuilder<AnnouncementsBloc, AnnouncementsState>(
        builder: (context, state) {
          if (state is AnnouncementsSuccess) {
            return MaterialStylePageBody(
              child: ListView.separated(
                padding: EdgeInsets.fromLTRB(8, 8, 8, 8 + MediaQuery.paddingOf(context).bottom),
                itemCount: state.filteredList.length,
                separatorBuilder: (context, index) => const Gap(8),
                itemBuilder: (context, index) {
                  final announcement = state.filteredList[index];
                  return MaterialStyleAnnouncementCard(
                    announcement: announcement,
                    lastReadAnnouncementId: state.lastReadAnnouncementId,
                  );
                },
              ),
            );
          }
          if (state is AnnouncementsFailure) {
            return MaterialStyleStatusPage(message: state.message);
          }

          return Center(
            child: CircularProgressIndicator(
              color: Theme.of(context).colorScheme.onSurface,
            ),
          );
        },
      ),
    );
  }
}
