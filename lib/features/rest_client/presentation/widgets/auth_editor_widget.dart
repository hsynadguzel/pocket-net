import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/auth_config.dart';

/// Editor widget for Bearer Token and Basic Authentication settings.
class AuthEditorWidget extends StatefulWidget {
  const AuthEditorWidget({
    super.key,
    required this.auth,
    required this.onChanged,
  });

  final AuthConfig auth;
  final ValueChanged<AuthConfig> onChanged;

  @override
  State<AuthEditorWidget> createState() => _AuthEditorWidgetState();
}

class _AuthEditorWidgetState extends State<AuthEditorWidget> {
  late final TextEditingController _tokenController;
  late final TextEditingController _userController;
  late final TextEditingController _passController;
  bool _obscureSecret = true;

  @override
  void initState() {
    super.initState();
    _tokenController = TextEditingController(
      text: switch (widget.auth) {
        BearerAuth(:final token) => token,
        _ => '',
      },
    );
    _userController = TextEditingController(
      text: switch (widget.auth) {
        BasicAuth(:final username) => username,
        _ => '',
      },
    );
    _passController = TextEditingController(
      text: switch (widget.auth) {
        BasicAuth(:final password) => password,
        _ => '',
      },
    );
  }

  @override
  void didUpdateWidget(covariant AuthEditorWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    switch (widget.auth) {
      case BearerAuth(:final token):
        if (_tokenController.text != token) _tokenController.text = token;
      case BasicAuth(:final username, :final password):
        if (_userController.text != username) _userController.text = username;
        if (_passController.text != password) _passController.text = password;
      case NoAuth():
        break;
    }
  }

  @override
  void dispose() {
    _tokenController.dispose();
    _userController.dispose();
    _passController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final selectedType = widget.auth.typeKey;
    final secondary = Theme.of(context).colorScheme.onSurfaceVariant;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SegmentedButton<String>(
          showSelectedIcon: false,
          segments: const [
            ButtonSegment(
              value: 'none',
              label: Text(
                'No Auth',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
            ButtonSegment(
              value: 'bearer',
              label: Text(
                'Bearer Token',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
            ButtonSegment(
              value: 'basic',
              label: Text(
                'Basic Auth',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                softWrap: false,
              ),
            ),
          ],
          selected: {selectedType},
          onSelectionChanged: (selection) {
            final next = selection.first;
            switch (next) {
              case 'bearer':
                widget.onChanged(BearerAuth(token: _tokenController.text));
              case 'basic':
                widget.onChanged(
                  BasicAuth(
                    username: _userController.text,
                    password: _passController.text,
                  ),
                );
              default:
                widget.onChanged(const NoAuth());
            }
          },
        ),
        const SizedBox(height: 14),
        switch (widget.auth) {
          NoAuth() => Padding(
            padding: const EdgeInsets.symmetric(vertical: 12),
            child: Text(
              'No Authorization header will be added to this request.',
              style: TextStyle(color: secondary, fontSize: 13),
            ),
          ),
          BearerAuth() => TextField(
            controller: _tokenController,
            obscureText: _obscureSecret,
            style: AppTheme.monoStyle(fontSize: 13),
            decoration: InputDecoration(
              labelText: 'Bearer Token',
              hintText: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...',
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureSecret
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                  size: 18,
                ),
                onPressed: () =>
                    setState(() => _obscureSecret = !_obscureSecret),
              ),
            ),
            onChanged: (token) => widget.onChanged(BearerAuth(token: token)),
          ),
          BasicAuth() => Column(
            children: [
              TextField(
                controller: _userController,
                style: AppTheme.monoStyle(fontSize: 13),
                decoration: const InputDecoration(
                  labelText: 'Username',
                  hintText: 'admin',
                ),
                onChanged: (username) => widget.onChanged(
                  BasicAuth(
                    username: username,
                    password: _passController.text,
                  ),
                ),
              ),
              const SizedBox(height: 10),
              TextField(
                controller: _passController,
                obscureText: _obscureSecret,
                style: AppTheme.monoStyle(fontSize: 13),
                decoration: InputDecoration(
                  labelText: 'Password',
                  hintText: '••••••••',
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureSecret
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 18,
                    ),
                    onPressed: () =>
                        setState(() => _obscureSecret = !_obscureSecret),
                  ),
                ),
                onChanged: (password) => widget.onChanged(
                  BasicAuth(
                    username: _userController.text,
                    password: password,
                  ),
                ),
              ),
            ],
          ),
        },
      ],
    );
  }
}
