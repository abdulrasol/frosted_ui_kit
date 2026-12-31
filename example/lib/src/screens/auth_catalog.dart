import 'package:material_ui/material_ui.dart';
import 'package:frosted_ui_kit/frosted_ui_kit.dart';

/// Shows the authentication screens with the in-memory demo backend.
///
/// A real application passes `AuthController(repository: ...)` instead.
class AuthCatalog extends StatefulWidget {
  /// Creates the authentication catalog page.
  const AuthCatalog({super.key});

  @override
  State<AuthCatalog> createState() => _AuthCatalogState();
}

class _AuthCatalogState extends State<AuthCatalog> {
  final AuthController _controller = AuthController.demo();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AuthScreen(controller: _controller);
}
