import 'package:flutter_test/flutter_test.dart';
import 'package:firewise_awareness/app.dart';
import 'package:firewise_awareness/data/checklist_data.dart';
import 'package:firewise_awareness/data/fire_catalog_data.dart';
import 'package:firewise_awareness/data/quiz_data.dart';
import 'package:firewise_awareness/state/app_state_controller.dart';

void main() {
  testWidgets('FirewiseApp starts on Sign In / Register AuthScreen', (tester) async {
    final controller = AppStateController();
    await tester.pumpWidget(FirewiseApp(controller: controller));

    expect(find.text('Firewise Awareness'), findsOneWidget);
    expect(find.text('Sign In'), findsWidgets);
    expect(find.text('Register'), findsOneWidget);

    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();
    expect(find.text('Full Name'), findsOneWidget);
    expect(find.text('Confirm Password'), findsOneWidget);
  });

  test('Bundled safety catalog and quiz data are complete', () {
    expect(FireCatalogData.fireClasses.length, 5);
    expect(FireCatalogData.passSteps.length, 4);
    expect(ChecklistData.lifeSafetyCategories.length, 4);
    expect(ChecklistData.goBagCategories.length, 5);
    expect(QuizData.questions.length, 15);
  });
}
