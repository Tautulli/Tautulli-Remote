import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/base/list_detail_layout.dart';
import '../../../../../core/widgets/base/image_gradient_background.dart';
import '../../../../../core/widgets/material/material_style_icon_card.dart';
import '../../../../settings/data/models/custom_header_model.dart';
import '../../../../settings/presentation/bloc/settings_bloc.dart';
import '../../../data/models/library_table_model.dart';
import '../../pages/material/material_style_library_details_page.dart';
import 'material_style_library_icon.dart';

class MaterialStyleLibraryCard extends StatelessWidget {
  final LibraryTableModel library;
  final Widget details;

  const MaterialStyleLibraryCard({
    super.key,
    required this.library,
    required this.details,
  });

  @override
  Widget build(BuildContext context) {
    return SelectedCardBorder(
      selected: ListDetailLayout.isSelected(context, ('library', library.sectionId)),
      color: Theme.of(context).colorScheme.primary,
      child: MaterialStyleIconCard(
        background: BlocBuilder<SettingsBloc, SettingsState>(
          builder: (context, state) {
            state as SettingsSuccess;

            return ImageGradientBackground(
              imageUri: library.backgroundUri,
              httpHeaders: {
                for (CustomHeaderModel headerModel in state.appSettings.activeServer.customHeaders)
                  headerModel.key: headerModel.value,
              },
            );
          },
        ),
        icon: MaterialStyleLibraryIcon(library: library),
        details: details,
        onTap: () async {
          await openDetail(
            context,
            builder: (context) => MaterialStyleLibraryDetailsPage(libraryTableModel: library),
            selectionKey: ('library', library.sectionId),
            fallbackRoute: (builder) => MaterialPageRoute(builder: builder),
          );
        },
      ),
    );
  }
}
