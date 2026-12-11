import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:tautulli_remote/core/widgets/base/details_item_column.dart';
import 'package:tautulli_remote/core/widgets/base/details_item_row.dart';

void main() {
  testWidgets('the title column fits the longest word, from 90 up to 40% of the width', (tester) async {
    Future<double> titleWidth(List<String> titles, {List<String> alignWith = const []}) async {
      await tester.pumpWidget(
        Directionality(
          textDirection: TextDirection.ltr,
          child: DefaultTextStyle(
            style: const TextStyle(fontSize: 10),
            child: Align(
              alignment: Alignment.topLeft,
              child: SizedBox(
                width: 400,
                child: DetailsItemColumn(
                  alignWith: alignWith,
                  children: [
                    for (final title in titles)
                      DetailsItemRow(title: title, item: const SizedBox(), titleColor: const Color(0xFF000000)),
                    const SizedBox(height: 8),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
      final widths = titles.map((title) => tester.getSize(find.text(title)).width).toSet();
      expect(widths, hasLength(1));
      return widths.single;
    }

    expect(await titleWidth(['User', 'Two Words']), 90);
    expect(await titleWidth(['User', 'Emplacement']), 110);
    expect(await titleWidth(['User'], alignWith: ['Emplacement']), 110);
    expect(await titleWidth(['User', 'Wiedergabegeräteinstellung']), 160);
  });
}
