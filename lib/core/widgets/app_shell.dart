import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:tdp_racing_next/core/providers.dart';
import 'package:tdp_racing_next/core/services/backup_service.dart';
import 'package:tdp_racing_next/core/services/github_export_service.dart';
import 'package:tdp_racing_next/core/services/photo_storage_service.dart';
import 'package:tdp_racing_next/core/theme/app_theme.dart';

class _NavEntry {
  const _NavEntry(this.path, this.label, this.icon);
  final String path;
  final String label;
  final IconData icon;
}

const _navigation = <_NavEntry>[
  _NavEntry('/dashboard', 'Visão geral', Icons.home_outlined),
  _NavEntry('/standings', 'Classificação', Icons.view_list_rounded),
  _NavEntry('/drivers', 'Pilotos', Icons.album_outlined),
  _NavEntry('/forecast', 'Simulação', Icons.insights_rounded),
  _NavEntry('/races', 'Corridas e resultados', Icons.flag_rounded),
  _NavEntry('/how', 'Como funciona', Icons.info_outline_rounded),
  _NavEntry('/import', 'Importar resultados', Icons.file_upload_outlined),
];

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  String get _pageTitle => _navigation
      .firstWhere(
        (item) => item.path == location,
        orElse: () =>
            const _NavEntry('/settings', 'Configurações', Icons.tune_rounded),
      )
      .label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final desktop = constraints.maxWidth >= 1320;
        if (isMobileReadOnly) {
          return _MobileAppShell(
            title: _pageTitle,
            location: location,
            child: child,
          );
        }
        return Scaffold(
          drawer: Drawer(
            width: desktop ? 330 : 320,
            elevation: 28,
            backgroundColor: TdpColors.surface,
            child: _Sidebar(location: location, showBrand: false),
          ),
          drawerScrimColor: const Color(0xB8000000),
          // Expand the routed canvas before applying the maximum content width.
          // Without a stretched body, the flexible area may shrink to the
          // intrinsic width of the dashboard and leave the rest of the window blank.
          body: SizedBox.expand(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _TopBar(title: _pageTitle, compact: !desktop),
                Expanded(
                  child: SizedBox.expand(
                    child: DecoratedBox(
                      decoration: const BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Color(0xFF0B0911),
                            Color(0xFF09080E),
                            Color(0xFF0D0B13),
                          ],
                        ),
                      ),
                      child: LayoutBuilder(
                        builder: (context, contentConstraints) {
                          final viewportWidth =
                              contentConstraints.hasBoundedWidth
                              ? contentConstraints.maxWidth
                              : MediaQuery.sizeOf(context).width;
                          final contentWidth = viewportWidth
                              .clamp(0.0, 1900.0)
                              .toDouble();

                          return Align(
                            alignment: Alignment.topCenter,
                            child: SizedBox(
                              width: contentWidth,
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(
                                  desktop ? 34 : 16,
                                  desktop ? 25 : 18,
                                  desktop ? 34 : 16,
                                  28,
                                ),
                                child: SizedBox(
                                  width: double.infinity,
                                  child: child,
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}


class _MobileAppShell extends ConsumerWidget {
  const _MobileAppShell({
    required this.title,
    required this.location,
    required this.child,
  });

  final String title;
  final String location;
  final Widget child;

  int get _selectedIndex => switch (location) {
    '/dashboard' => 0,
    '/standings' => 1,
    '/drivers' => 2,
    '/races' => 3,
    _ => 4,
  };

  void _openMore(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: TdpColors.surface,
      showDragHandle: true,
      builder: (sheetContext) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 18),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _MoreDestination(
                icon: Icons.insights_rounded,
                label: 'Simulação do campeonato',
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.go('/forecast');
                },
              ),
              _MoreDestination(
                icon: Icons.info_outline_rounded,
                label: 'Como funciona',
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.go('/how');
                },
              ),
              _MoreDestination(
                icon: Icons.cloud_sync_rounded,
                label: 'Conexão com GitHub',
                onTap: () {
                  Navigator.pop(sheetContext);
                  context.go('/settings');
                },
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Scaffold(
      backgroundColor: TdpColors.background,
      body: SizedBox.expand(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _MobileTopBar(title: title),
            Expanded(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                    colors: [
                      Color(0xFF0B0911),
                      Color(0xFF09080E),
                      Color(0xFF0D0B13),
                    ],
                  ),
                ),
                child: LayoutBuilder(
                  builder: (context, constraints) => SizedBox(
                    width: constraints.maxWidth,
                    height: constraints.maxHeight,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(14, 14, 14, 18),
                      child: child,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 72,
        selectedIndex: _selectedIndex,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        onDestinationSelected: (index) {
          switch (index) {
            case 0:
              context.go('/dashboard');
              break;
            case 1:
              context.go('/standings');
              break;
            case 2:
              context.go('/drivers');
              break;
            case 3:
              context.go('/races');
              break;
            default:
              _openMore(context);
              break;
          }
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded),
            label: 'Início',
          ),
          NavigationDestination(
            icon: Icon(Icons.emoji_events_outlined),
            selectedIcon: Icon(Icons.emoji_events_rounded),
            label: 'Ranking',
          ),
          NavigationDestination(
            icon: Icon(Icons.groups_outlined),
            selectedIcon: Icon(Icons.groups_rounded),
            label: 'Pilotos',
          ),
          NavigationDestination(
            icon: Icon(Icons.flag_outlined),
            selectedIcon: Icon(Icons.flag_rounded),
            label: 'Corridas',
          ),
          NavigationDestination(
            icon: Icon(Icons.grid_view_rounded),
            selectedIcon: Icon(Icons.grid_view_rounded),
            label: 'Mais',
          ),
        ],
      ),
    );
  }
}

class _MobileTopBar extends ConsumerWidget {
  const _MobileTopBar({required this.title});
  final String title;

  Future<void> _refresh(BuildContext context, WidgetRef ref) async {
    try {
      ref.invalidate(appSnapshotProvider);
      await ref.read(appSnapshotProvider.future);
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Dados do campeonato atualizados.')),
      );
    } catch (error) {
      if (!context.mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Não foi possível atualizar: $error')),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) => SafeArea(
    bottom: false,
    child: Container(
      height: 64,
      padding: const EdgeInsets.symmetric(horizontal: 13),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF09080F), Color(0xFF100D18)],
        ),
        border: Border(bottom: BorderSide(color: Color(0xFF30283A))),
      ),
      child: Row(
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: TdpColors.accent.withValues(alpha: .13),
              borderRadius: BorderRadius.circular(11),
              border: Border.all(color: TdpColors.accent.withValues(alpha: .4)),
            ),
            child: const Icon(
              Icons.sports_motorsports_rounded,
              color: TdpColors.accent,
              size: 20,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'TDP RACING',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.25,
                  ),
                ),
                Text(
                  title.toUpperCase(),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: TdpColors.muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                    letterSpacing: .9,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'Atualizar dados do GitHub',
            onPressed: () => _refresh(context, ref),
            icon: const Icon(Icons.sync_rounded, size: 22),
          ),
          IconButton(
            tooltip: 'Configurar GitHub',
            onPressed: () => context.go('/settings'),
            icon: const Icon(Icons.cloud_outlined, size: 21),
          ),
        ],
      ),
    ),
  );
}

class _MoreDestination extends StatelessWidget {
  const _MoreDestination({
    required this.icon,
    required this.label,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    leading: Icon(icon, color: TdpColors.accent),
    title: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)),
    trailing: const Icon(Icons.chevron_right_rounded, color: TdpColors.muted),
    onTap: onTap,
  );
}

class _Sidebar extends ConsumerWidget {
  const _Sidebar({required this.location, required this.showBrand});
  final String location;
  final bool showBrand;

  Future<void> _exportIndex(BuildContext context, WidgetRef ref) async {
    try {
      final snapshot = await ref.read(appSnapshotProvider.future);
      await GitHubExportService().saveIndex(snapshot);
      if (!context.mounted) return;
      Scaffold.maybeOf(context)?.closeDrawer();
      _notify(context, 'index.html exportado para GitHub Pages.');
    } catch (error) {
      if (!context.mounted) return;
      _notify(context, 'Não foi possível exportar: $error', error: true);
    }
  }

  void _notify(BuildContext context, String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? TdpColors.danger : TdpColors.accentDeep,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF100D17), Color(0xFF0B0911), Color(0xFF0B0A10)],
        ),
        border: Border(right: BorderSide(color: Color(0xFF2B2436), width: 1)),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 15),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (showBrand) ...[
                const _BrandLockup(),
                const SizedBox(height: 34),
              ] else
                const SizedBox(height: 70),
              Row(
                children: [
                  const Expanded(
                    child: Padding(
                      padding: EdgeInsets.only(left: 1),
                      child: Text(
                        'NAVEGAÇÃO',
                        style: TextStyle(
                          color: Color(0xFFA99EB8),
                          fontSize: 9,
                          fontWeight: FontWeight.w900,
                          letterSpacing: 2.1,
                        ),
                      ),
                    ),
                  ),
                  if (!showBrand)
                    SizedBox(
                      width: 36,
                      height: 36,
                      child: IconButton(
                        tooltip: 'Fechar menu',
                        padding: EdgeInsets.zero,
                        onPressed: () =>
                            Scaffold.maybeOf(context)?.closeDrawer(),
                        style: ButtonStyle(
                          backgroundColor: const WidgetStatePropertyAll(
                            Color(0xFF17131F),
                          ),
                          foregroundColor: const WidgetStatePropertyAll(
                            Color(0xFFD9D0E5),
                          ),
                          side: const WidgetStatePropertyAll(
                            BorderSide(color: Color(0xFF40364F)),
                          ),
                          shape: WidgetStatePropertyAll(
                            RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                          ),
                        ),
                        icon: const Icon(Icons.close_rounded, size: 18),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 14),
              const Divider(height: 1, color: Color(0xFF30283A)),
              const SizedBox(height: 17),
              Expanded(
                child: SingleChildScrollView(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (final item in _navigation)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: _SidebarButton(
                            label: item.label,
                            icon: item.icon,
                            selected: location == item.path,
                            onTap: () {
                              Scaffold.maybeOf(context)?.closeDrawer();
                              context.go(item.path);
                            },
                          ),
                        ),
                      const SizedBox(height: 8),
                      const Divider(height: 1, color: Color(0xFF30283A)),
                      const SizedBox(height: 9),
                      _SidebarButton(
                        label: 'Exportar index para GitHub',
                        icon: Icons.north_east_rounded,
                        selected: false,
                        onTap: () => _exportIndex(context, ref),
                      ),
                      const SizedBox(height: 6),
                      _SidebarButton(
                        label: 'Configurações',
                        icon: Icons.tune_rounded,
                        selected: location == '/settings',
                        onTap: () {
                          Scaffold.maybeOf(context)?.closeDrawer();
                          context.go('/settings');
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 13),
              const Divider(height: 1, color: Color(0xFF30283A)),
              const SizedBox(height: 15),
              const Padding(
                padding: EdgeInsets.only(left: 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'TDP RACING DESKTOP',
                      style: TextStyle(
                        color: Color(0xFFD5C8E9),
                        fontSize: 9,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.35,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Race Data  •  Versão 2.2.10',
                      style: TextStyle(
                        color: Color(0xFF8F879B),
                        fontSize: 10,
                        letterSpacing: .15,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BrandLockup extends StatelessWidget {
  const _BrandLockup();

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 43,
          height: 43,
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [Color(0xFF9F6BEE), Color(0xFF58358E)],
            ),
            borderRadius: BorderRadius.circular(13),
            boxShadow: [
              BoxShadow(
                color: TdpColors.accent.withValues(alpha: .22),
                blurRadius: 18,
                offset: const Offset(0, 5),
              ),
            ],
          ),
          child: const Icon(
            Icons.sports_motorsports_rounded,
            color: Colors.white,
            size: 23,
          ),
        ),
        const SizedBox(width: 11),
        const Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _BrandTitle(fontSize: 15),
              SizedBox(height: 3),
              Text(
                'RACE DATA  ·  CHAMPIONSHIP',
                style: TextStyle(
                  color: Color(0xFF9B91A8),
                  fontSize: 7.5,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.25,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _BrandTitle extends StatelessWidget {
  const _BrandTitle({this.fontSize = 17});
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: 'TDP ',
            style: TextStyle(
              color: const Color(0xFFF7F4FC),
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              letterSpacing: -.55,
            ),
          ),
          TextSpan(
            text: 'RACING',
            style: TextStyle(
              color: TdpColors.accent,
              fontSize: fontSize,
              fontWeight: FontWeight.w900,
              fontStyle: FontStyle.italic,
              letterSpacing: -.65,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
    );
  }
}

class _SidebarButton extends StatelessWidget {
  const _SidebarButton({
    required this.label,
    required this.icon,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = selected
        ? const Color(0xFFF8F4FF)
        : const Color(0xFFB9B1C4);
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(12),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        overlayColor: WidgetStatePropertyAll(
          TdpColors.accent.withValues(alpha: .09),
        ),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 180),
          curve: Curves.easeOutCubic,
          height: 53,
          decoration: BoxDecoration(
            gradient: selected
                ? const LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [Color(0xFF30213F), Color(0xFF1A1524)],
                  )
                : null,
            color: selected ? null : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: selected
                  ? TdpColors.accent.withValues(alpha: .58)
                  : Colors.transparent,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: TdpColors.accent.withValues(alpha: .10),
                      blurRadius: 17,
                      offset: const Offset(0, 4),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            children: [
              AnimatedContainer(
                duration: const Duration(milliseconds: 180),
                width: selected ? 3 : 0,
                height: 31,
                decoration: BoxDecoration(
                  color: TdpColors.accent,
                  borderRadius: BorderRadius.circular(8),
                ),
              ),
              const SizedBox(width: 13),
              Icon(
                icon,
                size: 20,
                color: selected
                    ? const Color(0xFFC8A8FF)
                    : const Color(0xFFA99FB5),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: foreground,
                    fontSize: 13.5,
                    fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                    letterSpacing: -.1,
                  ),
                ),
              ),
              if (selected)
                Container(
                  width: 5,
                  height: 5,
                  margin: const EdgeInsets.only(right: 13),
                  decoration: BoxDecoration(
                    color: TdpColors.accent,
                    shape: BoxShape.circle,
                    boxShadow: [
                      BoxShadow(
                        color: TdpColors.accent.withValues(alpha: .55),
                        blurRadius: 7,
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TopBar extends ConsumerWidget {
  const _TopBar({required this.title, required this.compact});
  final String title;
  final bool compact;

  Future<void> _runMenuAction(
    BuildContext context,
    WidgetRef ref,
    String action,
  ) async {
    try {
      switch (action) {
        case 'export':
          final snapshot = await ref.read(appSnapshotProvider.future);
          await GitHubExportService().saveIndex(snapshot);
          if (context.mounted)
            _notify(context, 'index.html exportado para GitHub Pages.');
          return;
        case 'package':
          final snapshot = await ref.read(appSnapshotProvider.future);
          await GitHubExportService().saveDataPackage(snapshot);
          if (context.mounted)
            _notify(context, 'Pacote pronto. Extraia o ZIP e envie data/ e images/ ao GitHub.');
          return;
        case 'backup':
          await BackupService(
            ref.read(raceRepositoryProvider),
            PhotoStorageService(),
          ).exportBackup();
          if (context.mounted) _notify(context, 'Backup do campeonato salvo.');
          return;
        case 'restore':
          final confirmed = await showDialog<bool>(
            context: context,
            builder: (dialogContext) => AlertDialog(
              title: const Text('Restaurar backup?'),
              content: const Text(
                'Os dados atuais serão substituídos. Faça um backup antes de continuar.',
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext, false),
                  child: const Text('Cancelar'),
                ),
                FilledButton(
                  onPressed: () => Navigator.pop(dialogContext, true),
                  child: const Text('Restaurar'),
                ),
              ],
            ),
          );
          if (confirmed != true) return;
          await BackupService(
            ref.read(raceRepositoryProvider),
            PhotoStorageService(),
          ).restoreBackup();
          ref.invalidate(appSnapshotProvider);
          if (context.mounted)
            _notify(context, 'Backup restaurado com sucesso.');
          return;
      }
    } catch (error) {
      if (context.mounted)
        _notify(context, 'Não foi possível concluir: $error', error: true);
    }
  }

  void _notify(BuildContext context, String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? TdpColors.danger : TdpColors.accentDeep,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final snapshot = ref.watch(appSnapshotProvider).value;
    final latestRace = snapshot != null && snapshot.races.isNotEmpty
        ? snapshot.races.last
        : null;
    return Container(
      height: compact ? 72 : 88,
      padding: EdgeInsets.symmetric(horizontal: compact ? 14 : 28),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.centerLeft,
          end: Alignment.centerRight,
          colors: [Color(0xFF09080F), Color(0xFF100D18)],
        ),
        border: Border(bottom: BorderSide(color: Color(0xFF30283A))),
      ),
      child: Row(
        children: [
          Builder(
            builder: (menuContext) => SizedBox(
              width: compact ? 42 : 46,
              height: compact ? 42 : 46,
              child: IconButton(
                tooltip: 'Abrir navegação',
                padding: EdgeInsets.zero,
                onPressed: () => Scaffold.of(menuContext).openDrawer(),
                style: ButtonStyle(
                  backgroundColor: const WidgetStatePropertyAll(
                    Color(0xFF17131F),
                  ),
                  foregroundColor: const WidgetStatePropertyAll(
                    Color(0xFFF0E8FB),
                  ),
                  side: const WidgetStatePropertyAll(
                    BorderSide(color: Color(0xFF514064)),
                  ),
                  shape: WidgetStatePropertyAll(
                    RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                    ),
                  ),
                ),
                icon: const Icon(Icons.menu_rounded, size: 23),
              ),
            ),
          ),
          SizedBox(width: compact ? 10 : 14),
          Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _BrandTitle(fontSize: 21),
              const SizedBox(height: 3),
              const Text(
                'RACE DATA  ·  CHAMPIONSHIP',
                style: TextStyle(
                  color: Color(0xFF9B91A8),
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.35,
                ),
              ),
            ],
          ),
          if (!compact) ...[
            const SizedBox(width: 24),
            Container(width: 1, height: 43, color: TdpColors.border),
            const SizedBox(width: 23),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.15,
                      fontSize: 12,
                      color: TdpColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'TDP RACING  /  PERFORMANCE CENTER',
                    style: TextStyle(
                      color: TdpColors.muted,
                      fontSize: 9,
                      letterSpacing: 1.25,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
            _HeaderChip(
              icon: Icons.calendar_month_rounded,
              label: 'TEMPORADA',
              value: '2025 / 2026',
            ),
            const SizedBox(width: 10),
            _HeaderChip(
              icon: Icons.storage_rounded,
              label: 'DADOS LOCAIS',
              value: '${snapshot?.results.length ?? 0} registros',
              positive: true,
            ),
            const SizedBox(width: 12),
            Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'ÚLTIMA ETAPA',
                  style: TextStyle(
                    color: TdpColors.muted,
                    fontSize: 8,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  latestRace?.name ?? 'SEM ETAPAS',
                  style: const TextStyle(
                    fontWeight: FontWeight.w900,
                    fontSize: 11,
                  ),
                ),
              ],
            ),
            const SizedBox(width: 14),
            FilledButton.icon(
              onPressed: () => _runMenuAction(context, ref, 'package'),
              icon: const Icon(Icons.cloud_upload_rounded, size: 16),
              label: const Text('Gerar pacote GitHub'),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 15,
                  vertical: 13,
                ),
                textStyle: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ),
            const SizedBox(width: 8),
          ] else ...[
            const SizedBox(width: 13),
            Expanded(
              child: Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: TdpColors.muted,
                  fontSize: 11,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
          PopupMenuButton<String>(
            tooltip: 'Mais ações',
            onSelected: (value) => _runMenuAction(context, ref, value),
            icon: const Icon(
              Icons.more_horiz_rounded,
              color: TdpColors.muted,
              size: 25,
            ),
            color: TdpColors.surfaceRaised,
            itemBuilder: (context) => const [
              PopupMenuItem(
                value: 'export',
                child: ListTile(
                  dense: true,
                  leading: Icon(Icons.language_rounded),
                  title: Text('Exportar index.html'),
                ),
              ),
              PopupMenuItem(
                value: 'package',
                child: ListTile(
                  dense: true,
                  leading: Icon(Icons.cloud_upload_rounded),
                  title: Text('Exportar dados + imagens para GitHub'),
                ),
              ),
              PopupMenuItem(
                value: 'backup',
                child: ListTile(
                  dense: true,
                  leading: Icon(Icons.backup_rounded),
                  title: Text('Salvar backup JSON'),
                ),
              ),
              PopupMenuItem(
                value: 'restore',
                child: ListTile(
                  dense: true,
                  leading: Icon(Icons.settings_backup_restore_rounded),
                  title: Text('Restaurar backup'),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeaderChip extends StatelessWidget {
  const _HeaderChip({
    required this.icon,
    required this.label,
    required this.value,
    this.positive = false,
  });
  final IconData icon;
  final String label;
  final String value;
  final bool positive;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
    decoration: BoxDecoration(
      color: const Color(0xFF15111D),
      borderRadius: BorderRadius.circular(11),
      border: Border.all(color: TdpColors.border),
    ),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          icon,
          color: positive ? TdpColors.lime : TdpColors.accent,
          size: 14,
        ),
        const SizedBox(width: 7),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              label,
              style: const TextStyle(
                color: TdpColors.muted,
                fontSize: 7,
                fontWeight: FontWeight.w900,
                letterSpacing: .9,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              value,
              style: const TextStyle(
                color: TdpColors.text,
                fontSize: 9,
                fontWeight: FontWeight.w900,
              ),
            ),
          ],
        ),
      ],
    ),
  );
}
