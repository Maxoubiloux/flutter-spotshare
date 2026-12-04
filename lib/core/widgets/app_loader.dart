import 'package:material_ui/material_ui.dart';

/// Centered progress indicator used for every loading state.
class AppLoader extends StatelessWidget {
  const AppLoader({super.key});

  @override
  Widget build(BuildContext context) {
    return const Center(child: CircularProgressIndicator());
  }
}
