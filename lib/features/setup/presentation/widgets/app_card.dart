import 'package:fluent_ui/fluent_ui.dart';
import '../../data/models/app_model.dart';
import '../../../../core/theme/theme.dart';

class AppCard extends StatefulWidget {
  final AppModel app;
  final VoidCallback onTap;

  const AppCard({super.key, required this.app, required this.onTap});

  @override
  State<AppCard> createState() => _AppCardState();
}

class _AppCardState extends State<AppCard> {
  bool _isHovered = false;

  @override
  Widget build(BuildContext context) {
    Color borderColor = ObsidianFluxTheme.outline;
    Color cardBg = ObsidianFluxTheme.surface;
    double scale = 1.0;

    if (widget.app.status == AppStatus.selected) {
      borderColor = ObsidianFluxTheme.primary;
      cardBg = ObsidianFluxTheme.surfaceContainer;
    } else if (widget.app.status == AppStatus.completed) {
      borderColor = ObsidianFluxTheme.success;
    } else if (widget.app.status == AppStatus.error) {
      borderColor = ObsidianFluxTheme.error;
    }

    if (_isHovered) {
      scale = 1.03;
      if (widget.app.status == AppStatus.idle) {
        borderColor = ObsidianFluxTheme.primary.withOpacity(0.5);
      }
    }

    return MouseRegion(
      cursor:
          widget.app.status == AppStatus.idle ||
              widget.app.status == AppStatus.selected
          ? SystemMouseCursors.click
          : SystemMouseCursors.basic,
      onEnter: (_) => setState(() => _isHovered = true),
      onExit: (_) => setState(() => _isHovered = false),
      child: GestureDetector(
        onTap:
            widget.app.status == AppStatus.idle ||
                widget.app.status == AppStatus.selected
            ? widget.onTap
            : null,
        child: AnimatedScale(
          scale: scale,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeInOut,
          child: Container(
            width: 105,
            height: 120,
            decoration: BoxDecoration(
              color: cardBg,
              borderRadius: BorderRadius.circular(10.0),
              border: Border.all(color: borderColor, width: 1.5),
              boxShadow: _isHovered && widget.app.status == AppStatus.selected
                  ? [
                      BoxShadow(
                        color: ObsidianFluxTheme.primary.withOpacity(0.2),
                        blurRadius: 6.0,
                        spreadRadius: 1.0,
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              children: [
                PositionPoint(
                  right: 8.0,
                  top: 8.0,
                  child: _buildCheckboxIndicator(),
                ),
                Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const SizedBox(height: 12.0),
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: const Color(0xFF0F0F0F).withOpacity(0.5),
                          borderRadius: BorderRadius.circular(8.0),
                          border: Border.all(
                            color: ObsidianFluxTheme.outline.withOpacity(0.5),
                            width: 1.0,
                          ),
                        ),
                        child: Center(
                          child: Icon(
                            _getAppIcon(),
                            color: widget.app.status == AppStatus.selected
                                ? ObsidianFluxTheme.primary
                                : ObsidianFluxTheme.onSurfaceMuted,
                            size: 20,
                          ),
                        ),
                      ),
                      const SizedBox(height: 10.0),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 4.0),
                        child: Text(
                          widget.app.name,
                          style: const TextStyle(
                            color: ObsidianFluxTheme.onSurface,
                            fontSize: 12.0,
                            fontWeight: FontWeight.w600,
                          ),
                          textAlign: TextAlign.center,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      if (widget.app.status == AppStatus.downloading ||
                          widget.app.status == AppStatus.installing)
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            widget.app.status == AppStatus.downloading
                                ? "${(widget.app.progress * 100).toStringAsFixed(0)}%"
                                : "installing",
                            style: const TextStyle(
                              color: ObsidianFluxTheme.primary,
                              fontSize: 9.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else if (widget.app.status == AppStatus.error)
                        const Padding(
                          padding: EdgeInsets.symmetric(horizontal: 8.0),
                          child: Text(
                            "error",
                            style: TextStyle(
                              color: ObsidianFluxTheme.error,
                              fontSize: 9.0,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        )
                      else
                        const SizedBox(height: 11.0),
                    ],
                  ),
                ),
                if (widget.app.status == AppStatus.downloading ||
                    widget.app.status == AppStatus.installing)
                  PositionPoint(
                    left: 4.0,
                    right: 4.0,
                    bottom: 0.0,
                    child: ClipRRect(
                      borderRadius: const BorderRadius.vertical(
                        bottom: Radius.circular(10.0),
                      ),
                      child: SizedBox(
                        height: 3.0,
                        child: ProgressBar(
                          value: widget.app.progress * 100,
                          activeColor: ObsidianFluxTheme.primary,
                          backgroundColor: Colors.transparent,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildCheckboxIndicator() {
    switch (widget.app.status) {
      case AppStatus.selected:
        return Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: ObsidianFluxTheme.primary,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(FluentIcons.accept, color: Colors.white, size: 8),
          ),
        );
      case AppStatus.completed:
        return Container(
          width: 14,
          height: 14,
          decoration: const BoxDecoration(
            color: ObsidianFluxTheme.success,
            shape: BoxShape.circle,
          ),
          child: const Center(
            child: Icon(FluentIcons.accept, color: Colors.white, size: 8),
          ),
        );

      case AppStatus.error:
        return const Icon(
          FluentIcons.status_error_full,
          color: ObsidianFluxTheme.error,
          size: 14,
        );
      case AppStatus.downloading:
      case AppStatus.installing:
        return const SizedBox(
          width: 12,
          height: 12,
          child: ProgressRing(
            strokeWidth: 1.5,
            activeColor: ObsidianFluxTheme.primary,
          ),
        );
      case AppStatus.idle:
        return Container(
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            color: Colors.transparent,
            shape: BoxShape.circle,
            border: Border.all(
              color: ObsidianFluxTheme.onSurfaceMuted.withOpacity(0.4),
              width: 1.5,
            ),
          ),
        );
    }
  }

  IconData _getAppIcon() {
    switch (widget.app.id) {
      case 'vscode':
        return FluentIcons.code;
      case 'github_desktop':
        return FluentIcons.open_source;
      case 'git':
        return FluentIcons.branch_merge;
      case 'etcher':
        return FluentIcons.save_as;
      case 'awesome_cli_agents':
      case 'awesome_ai_cli':
      case 'awesome_ai_agents':
      case 'awesome_healthcare_ai':
      case 'awesome_open_source_ai':
      case 'awesome_ai_apps':
        return FluentIcons.bookmarks;
      case 'claude':
      case 'claude_cli':
        return FluentIcons.chat;
      case 'codex':
      case 'codex_cli':
        return FluentIcons.code;
      case 'antigravity':
      case 'antigravity2':
      case 'antigravity_cli':
        return FluentIcons.rocket;
      case 'obsidian':
        return FluentIcons.edit;
      case 'qbittorrent':
        return FluentIcons.download;
      case 'mixxx':
        return FluentIcons.music_in_collection;
      case 'bleachbit':
        return FluentIcons.broom;
      case 'irfanview':
        return FluentIcons.photo2;
      case 'sevenzip':
        return FluentIcons.fabric_folder;
      case 'sharex':
        return FluentIcons.camera;
      case 'potplayer':
        return FluentIcons.video;
      case 'revouninstaller':
        return FluentIcons.delete;
      case 'adspower':
        return FluentIcons.shield;
      case 'happ':
        return FluentIcons.app_icon_default;
      case 'chrome':
        return FluentIcons.globe;
      case 'klite':
        return FluentIcons.video;
      case 'rtss':
        return FluentIcons.diagnostic;
      case 'steam':
        return FluentIcons.game;
      case 'capcut':
        return FluentIcons.video;
      case 'telegram':
        return FluentIcons.send;
      default:
        return FluentIcons.all_apps;
    }
  }
}

class PositionPoint extends StatelessWidget {
  final double? left;
  final double? top;
  final double? right;
  final double? bottom;
  final Widget child;

  const PositionPoint({
    super.key,
    this.left,
    this.top,
    this.right,
    this.bottom,
    required this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Positioned(
      left: left,
      top: top,
      right: right,
      bottom: bottom,
      child: child,
    );
  }
}
