import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gap/gap.dart';
import 'package:material_ui/material_ui.dart';
import 'package:quiver/strings.dart';

import '../../../../../core/database/data/models/server_model.dart';
import '../../../../../core/pages/material/material_style_status_page.dart';
import '../../../../../core/types/bloc_status.dart';
import '../../../../../core/widgets/material/material_style_page_body.dart';
import '../../../../../core/widgets/material/material_style_refresh_indicator.dart';
import '../../bloc/metadata_bloc.dart';
import '../base/media_details_tab_details.dart';
import 'material_style_media_details_tab_summary.dart';

class MaterialStyleMediaDetailsTab extends StatefulWidget {
  final ServerModel server;
  final int ratingKey;

  const MaterialStyleMediaDetailsTab({
    super.key,
    required this.server,
    required this.ratingKey,
  });

  @override
  State<MaterialStyleMediaDetailsTab> createState() => _MaterialStyleMediaDetailsTabState();
}

class _MaterialStyleMediaDetailsTabState extends State<MaterialStyleMediaDetailsTab> {
  @override
  void initState() {
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<MetadataBloc, MetadataState>(
      builder: (context, state) {
        return MaterialStyleRefreshIndicator(
          loading: state.status == BlocStatus.initial,
          empty: state.metadata == null,
          onRefresh: () {
            context.read<MetadataBloc>().add(
              MetadataFetched(
                server: widget.server,
                ratingKey: widget.ratingKey,
                freshFetch: true,
              ),
            );

            return Future.value();
          },
          child: MaterialStylePageBody(
            child: Builder(
              builder: (context) {
                if (state.status == BlocStatus.failure) {
                  return MaterialStyleStatusPage(
                    scrollable: true,
                    message: state.message ?? '',
                    suggestion: state.suggestion ?? '',
                  );
                }

                if (state.metadata != null) {
                  return ListView(
                    padding: EdgeInsets.fromLTRB(8, 0, 8, 8 + MediaQuery.paddingOf(context).bottom),
                    children: [
                      if (isNotBlank(state.metadata?.tagline) || isNotBlank(state.metadata?.summary))
                        MaterialStyleMediaDetailsTabSummary(metadata: state.metadata),
                      const Gap(8),
                      MediaDetailsTabDetails(
                        metadata: state.metadata,
                        titleColor: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ],
                  );
                }

                return const SizedBox();
              },
            ),
          ),
        );
      },
    );
  }
}
