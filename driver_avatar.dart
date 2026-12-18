import 'dart:io';

import 'package:material_ui/material_ui.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';
import 'package:tdp_racing_next/data/database/app_database.dart';

class DriverAvatar extends StatelessWidget {
  const DriverAvatar({super.key, required this.driver, this.size = 44});

  final Driver driver;
  final double size;

  @override
  Widget build(BuildContext context) {
    final localPath = driver.photoPath;
    if (localPath != null && localPath.isNotEmpty) {
      final file = File(localPath);
      if (file.existsSync()) {
        return ClipOval(
          child: Image.file(
            file,
            width: size,
            height: size,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) => _fallback(),
          ),
        );
      }
    }
    final url = driver.photoUrl;
    if (url != null && url.startsWith('http')) {
      return ClipOval(
        child: Image.network(
          url,
          width: size,
          height: size,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _fallback(),
        ),
      );
    }
    return _fallback();
  }

  Widget _fallback() => Container(
    width: size,
    height: size,
    alignment: Alignment.center,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: TdpColors.surfaceRaised,
      border: Border.all(color: TdpColors.border),
    ),
    child: Text(
      driver.name.isEmpty ? '?' : driver.name.substring(0, 1),
      style: TextStyle(
        fontSize: size * .38,
        fontWeight: FontWeight.w900,
        color: TdpColors.accent,
      ),
    ),
  );
}
