import 'package:material_ui/material_ui.dart';

import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_theme.dart';
import '../../domain/entities/http_method.dart';

/// Returns the semantic color assigned to an [HttpMethod].
Color colorForHttpMethod(HttpMethod method) {
  return switch (method) {
    HttpMethod.get => AppColors.methodGet,
    HttpMethod.post => AppColors.methodPost,
    HttpMethod.put => AppColors.methodPut,
    HttpMethod.patch => AppColors.methodPatch,
    HttpMethod.delete => AppColors.methodDelete,
  };
}

/// Returns the semantic color assigned to an HTTP status code.
Color colorForStatusCode(int statusCode) {
  if (statusCode >= 200 && statusCode < 300) return AppColors.success;
  if (statusCode >= 300 && statusCode < 400) return AppColors.info;
  if (statusCode >= 400 && statusCode < 500) return AppColors.warning;
  return AppColors.error;
}

/// Compact monospace badge displaying an HTTP method.
class HttpMethodBadge extends StatelessWidget {
  const HttpMethodBadge({
    super.key,
    required this.method,
    this.fontSize = 11,
  });

  final HttpMethod method;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final color = colorForHttpMethod(method);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(5),
        border: Border.all(color: color.withValues(alpha: 0.45)),
      ),
      child: Text(
        method.label,
        style: AppTheme.monoStyle(
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}
