import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:noir/theme/app_theme.dart';

class NoirSidebar extends StatefulWidget {
  const NoirSidebar({
    super.key,
    required this.animation,
    required this.activeItem,
    required this.onSelectItem,
    required this.onClose,
  });

  final Animation<double> animation;
  final String activeItem;
  final ValueChanged<String> onSelectItem;
  final VoidCallback onClose;

  @override
  State<NoirSidebar> createState() => _NoirSidebarState();
}

class _NoirSidebarState extends State<NoirSidebar> {
  bool _crossfade = true;
  bool _autoplay = true;
  bool _hqAudio = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: widget.animation,
      builder: (BuildContext context, Widget? child) {
        final double value = Curves.fastOutSlowIn.transform(widget.animation.value);
        return Transform.translate(
          offset: Offset(-280 * (1 - value), 0),
          child: Opacity(
            opacity: value,
            child: child,
          ),
        );
      },
      child: Container(
        width: 280,
        decoration: const BoxDecoration(
          color: AppTheme.black,
          border: Border(
            right: BorderSide(color: AppTheme.g80, width: 1),
          ),
        ),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    Text(
                      'NOIR.',
                      style: GoogleFonts.bebasNeue(
                        fontSize: 24,
                        letterSpacing: 3,
                        color: AppTheme.white,
                      ),
                    ),
                    const Spacer(),
                    InkWell(
                      onTap: widget.onClose,
                      child: SizedBox(
                        width: 28,
                        height: 28,
                        child: Center(
                          child: Text(
                            '✕',
                            style: GoogleFonts.dmMono(
                              fontSize: 12,
                              color: AppTheme.g40,
                              letterSpacing: 1,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                Expanded(
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        _SectionLabel(label: 'Navigate'),
                        const SizedBox(height: 6),
                        _SidebarNavItem(
                          icon: Icons.home_outlined,
                          label: 'Home',
                          active: widget.activeItem == 'home',
                          onTap: () => widget.onSelectItem('home'),
                        ),
                        _SidebarNavItem(
                          icon: Icons.travel_explore_outlined,
                          label: 'Discover',
                          active: widget.activeItem == 'discover',
                          onTap: () => widget.onSelectItem('discover'),
                        ),
                        _SidebarNavItem(
                          icon: Icons.bar_chart,
                          label: 'Charts',
                          active: widget.activeItem == 'charts',
                          onTap: () => widget.onSelectItem('charts'),
                        ),
                        _SidebarNavItem(
                          icon: Icons.radio_outlined,
                          label: 'Radio',
                          active: widget.activeItem == 'radio',
                          onTap: () => widget.onSelectItem('radio'),
                        ),
                        const SizedBox(height: 16),
                        _SectionLabel(label: 'Library'),
                        const SizedBox(height: 6),
                        _SidebarNavItem(
                          icon: Icons.favorite_border,
                          label: 'Liked Songs',
                          active: widget.activeItem == 'liked',
                          onTap: () => widget.onSelectItem('liked'),
                        ),
                        _SidebarNavItem(
                          icon: Icons.queue_music,
                          label: 'Playlists',
                          active: widget.activeItem == 'library-playlists',
                          onTap: () => widget.onSelectItem('library-playlists'),
                        ),
                        _SidebarNavItem(
                          icon: Icons.history,
                          label: 'Recently Played',
                          active: widget.activeItem == 'recently-played',
                          onTap: () => widget.onSelectItem('recently-played'),
                        ),
                        const SizedBox(height: 16),
                        _SectionLabel(label: 'Playlists'),
                        const SizedBox(height: 6),
                        _PlaylistItem(
                          number: '01',
                          label: 'Late Night Drive',
                          active: widget.activeItem == 'playlist-01',
                          onTap: () => widget.onSelectItem('playlist-01'),
                        ),
                        _PlaylistItem(
                          number: '02',
                          label: 'Focus Mode',
                          active: widget.activeItem == 'playlist-02',
                          onTap: () => widget.onSelectItem('playlist-02'),
                        ),
                        _PlaylistItem(
                          number: '03',
                          label: 'Rainy Day',
                          active: widget.activeItem == 'playlist-03',
                          onTap: () => widget.onSelectItem('playlist-03'),
                        ),
                        _PlaylistItem(
                          number: '04',
                          label: '4AM Thoughts',
                          active: widget.activeItem == 'playlist-04',
                          onTap: () => widget.onSelectItem('playlist-04'),
                        ),
                        const SizedBox(height: 16),
                        _SectionLabel(label: 'Preferences'),
                        const SizedBox(height: 6),
                        _PreferenceToggleRow(
                          label: 'Crossfade',
                          enabled: _crossfade,
                          onTap: () => setState(() => _crossfade = !_crossfade),
                        ),
                        _PreferenceToggleRow(
                          label: 'Autoplay',
                          enabled: _autoplay,
                          onTap: () => setState(() => _autoplay = !_autoplay),
                        ),
                        _PreferenceToggleRow(
                          label: 'HQ Audio',
                          enabled: _hqAudio,
                          onTap: () => setState(() => _hqAudio = !_hqAudio),
                        ),
                      ],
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
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 8),
      child: Text(
        label.toUpperCase(),
        style: GoogleFonts.dmMono(
          fontSize: 9,
          color: AppTheme.g40,
          letterSpacing: 3,
        ),
      ),
    );
  }
}

class _SidebarNavItem extends StatelessWidget {
  const _SidebarNavItem({
    required this.icon,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 34,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: active ? AppTheme.white : AppTheme.black,
              width: active ? 2 : 0,
            ),
          ),
        ),
        child: Row(
          children: <Widget>[
            Icon(
              icon,
              size: 13,
              color: active ? AppTheme.white : AppTheme.g40,
            ),
            const SizedBox(width: 10),
            Text(
              label,
              style: GoogleFonts.dmMono(
                fontSize: 12,
                color: active ? AppTheme.white : AppTheme.g40,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PlaylistItem extends StatelessWidget {
  const _PlaylistItem({
    required this.number,
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String number;
  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: Container(
        height: 36,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        decoration: BoxDecoration(
          border: Border(
            left: BorderSide(
              color: active ? AppTheme.white : AppTheme.black,
              width: active ? 2 : 0,
            ),
          ),
        ),
        child: Row(
          children: <Widget>[
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: AppTheme.g80,
                border: Border.all(color: AppTheme.g60, width: 1),
              ),
              alignment: Alignment.center,
              child: Text(
                number,
                style: GoogleFonts.dmMono(
                  fontSize: 9,
                  color: AppTheme.g40,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.dmMono(
                  fontSize: 12,
                  color: active ? AppTheme.white : AppTheme.g40,
                  letterSpacing: 0.5,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _PreferenceToggleRow extends StatelessWidget {
  const _PreferenceToggleRow({
    required this.label,
    required this.enabled,
    required this.onTap,
  });

  final String label;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      child: SizedBox(
        height: 34,
        child: Row(
          children: <Widget>[
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                label,
                style: GoogleFonts.dmMono(
                  fontSize: 10,
                  color: AppTheme.g40,
                  letterSpacing: 0.5,
                ),
              ),
            ),
            _NoirToggleSwitch(enabled: enabled),
            const SizedBox(width: 8),
          ],
        ),
      ),
    );
  }
}

class _NoirToggleSwitch extends StatelessWidget {
  const _NoirToggleSwitch({required this.enabled});

  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 36,
      height: 20,
      decoration: BoxDecoration(
        color: AppTheme.g80,
        border: Border.all(color: AppTheme.g60, width: 1),
        borderRadius: BorderRadius.circular(2),
      ),
      child: Stack(
        children: <Widget>[
          AnimatedPositioned(
            duration: const Duration(milliseconds: 180),
            curve: Curves.fastOutSlowIn,
            left: enabled ? 20 : 2,
            top: 2,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: enabled ? AppTheme.white : AppTheme.g40,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
