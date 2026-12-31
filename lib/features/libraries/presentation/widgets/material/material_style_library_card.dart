import 'package:material_ui/material_ui.dart';

import '../../../../../core/widgets/base/image_gradient_background.dart';
import '../../../../../core/widgets/material/material_style_icon_card.dart';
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
    return MaterialStyleIconCard(
      background: ImageGradientBackground(
        imageUri: library.backgroundUri,
      ),
      icon: MaterialStyleLibraryIcon(library: library),
      details: details,
      onTap: () async {
        await Navigator.of(context).push(
          MaterialPageRoute(
            builder: (context) => MaterialStyleLibraryDetailsPage(
              libraryTableModel: library,
            ),
          ),
        );
      },
    );
  }
}
