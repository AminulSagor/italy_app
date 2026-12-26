import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../core/widgets/redesign_surface.dart';

class HomeGradientIcon extends StatelessWidget {
  const HomeGradientIcon({
    required this.icon,
    required this.colors,
    this.size = 42,
    super.key,
  });

  final IconData icon;
  final List<Color> colors;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: colors,
        ),
        borderRadius: BorderRadius.circular((size / 3).w),
        border: Border.all(color: Colors.white.withValues(alpha: 0.35)),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: colors.last.withValues(alpha: 0.28),
            blurRadius: 8.w,
            offset: Offset(0, 4.w),
          ),
        ],
      ),
      child: Icon(icon, size: 25.w, color: Colors.white),
    );
  }
}

class HomeRoundArrow extends StatelessWidget {
  const HomeRoundArrow({
    required this.color,
    required this.borderColor,
    this.icon = Icons.chevron_right_rounded,
    this.size = 28,
    this.iconSize = 20,
    super.key,
  });

  final Color color;
  final Color borderColor;
  final IconData icon;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size.w,
      height: size.w,
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.9),
        shape: BoxShape.circle,
        border: Border.all(color: borderColor),
      ),
      child: Icon(icon, size: iconSize.w, color: color),
    );
  }
}

/// Full-width tile, such as Play & Learn and Career Tracks.
class HomeWideTile extends StatelessWidget {
  const HomeWideTile({
    required this.title,
    required this.titleColor,
    required this.icon,
    required this.iconColors,
    required this.colors,
    required this.edgeColor,
    required this.arrow,
    required this.onTap,
    super.key,
  });

  final String title;
  final Color titleColor;
  final IconData icon;
  final List<Color> iconColors;
  final List<Color> colors;
  final Color edgeColor;
  final Widget arrow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RedesignSurface(
      radius: 40,
      edgeColor: edgeColor,
      gradient: LinearGradient(colors: colors),
      glow: Colors.black.withValues(alpha: 0.05),
      onTap: onTap,
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.w),
      child: Row(
        children: <Widget>[
          HomeGradientIcon(icon: icon, colors: iconColors, size: 46),
          SizedBox(width: 13.w),
          Expanded(
            child: _TileTitle(title: title, color: titleColor),
          ),
          SizedBox(width: 8.w),
          arrow,
        ],
      ),
    );
  }
}

/// Half-width tile in the Skill Builders grid.
class HomeSkillTile extends StatelessWidget {
  const HomeSkillTile({
    required this.title,
    required this.titleColor,
    required this.icon,
    required this.iconColors,
    required this.colors,
    required this.edgeColor,
    required this.onTap,
    this.arrow,
    super.key,
  });

  final String title;
  final Color titleColor;
  final IconData icon;
  final List<Color> iconColors;
  final List<Color> colors;
  final Color edgeColor;
  final Widget? arrow;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return RedesignSurface(
      radius: 32,
      edgeColor: edgeColor,
      gradient: LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: colors,
      ),
      glow: Colors.black.withValues(alpha: 0.05),
      onTap: onTap,
      padding: EdgeInsets.fromLTRB(16.w, 16.w, 16.w, 14.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: <Widget>[
              HomeGradientIcon(icon: icon, colors: iconColors),
              ?arrow,
            ],
          ),
          SizedBox(height: 17.w),
          _TileTitle(title: title, color: titleColor),
        ],
      ),
    );
  }
}

class _TileTitle extends StatelessWidget {
  const _TileTitle({required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      maxLines: 2,
      overflow: TextOverflow.ellipsis,
      style: TextStyle(
        fontSize: 15.sp,
        height: 1.33,
        letterSpacing: -0.1,
        fontWeight: FontWeight.w700,
        color: color,
      ),
    );
  }
}

class HomeSkillBuilders extends StatelessWidget {
  const HomeSkillBuilders({
    required this.onImportantVerbs,
    required this.onSurvivalItalian,
    required this.onCareerTracks,
    required this.onCefrTest,
    required this.onCils,
    super.key,
  });

  final VoidCallback onImportantVerbs;
  final VoidCallback onSurvivalItalian;
  final VoidCallback onCareerTracks;
  final VoidCallback onCefrTest;
  final VoidCallback onCils;

  @override
  Widget build(BuildContext context) {
    final List<Widget> examTiles = <Widget>[
      HomeSkillTile(
        title: 'hr_cefr_test'.tr,
        titleColor: const Color(0xFF2E1065),
        icon: Icons.quiz_rounded,
        iconColors: const <Color>[Color(0xFF8B5CF6), Color(0xFF9333EA)],
        colors: const <Color>[
          Color(0xFFEDE9FE),
          Color(0xFFFAF5FF),
          Color(0xFFEEF2FF),
        ],
        edgeColor: const Color(0xFFDDD6FE),
        arrow: const HomeRoundArrow(
          color: Color(0xFF6D28D9),
          borderColor: Color(0xFFDDD6FE),
        ),
        onTap: onCefrTest,
      ),
      HomeSkillTile(
        title: 'CILS',
        titleColor: const Color(0xFF4C0519),
        icon: Icons.verified_rounded,
        iconColors: const <Color>[Color(0xFFF43F5E), Color(0xFFF97316)],
        colors: const <Color>[
          Color(0xFFFFE4E6),
          Color(0xFFFFF7ED),
          Color(0xFFFEFCE8),
        ],
        edgeColor: const Color(0xFFFECDD3),
        arrow: const HomeRoundArrow(
          color: Color(0xFFBE123C),
          borderColor: Color(0xFFFECDD3),
        ),
        onTap: onCils,
      ),
    ];

    return Column(
      children: <Widget>[
        _TileRow(
          tiles: <Widget>[
            HomeSkillTile(
              title: 'gen_important_verbs'.tr,
              titleColor: const Color(0xFF022C22),
              icon: Icons.bolt_rounded,
              iconColors: const <Color>[Color(0xFF10B981), Color(0xFF0D9488)],
              colors: const <Color>[
                Color(0xFFD1FAE5),
                Color(0xFFECFDF5),
                Color(0xFFF0FDFA),
              ],
              edgeColor: const Color(0xFFA7F3D0),
              onTap: onImportantVerbs,
            ),
            HomeSkillTile(
              title: 'gen_survival_italian'.tr,
              titleColor: const Color(0xFF451A03),
              icon: Icons.work_rounded,
              iconColors: const <Color>[Color(0xFFF59E0B), Color(0xFFF97316)],
              colors: const <Color>[Color(0xFFFEF9C3), Color(0xFFFDF4D3)],
              edgeColor: const Color(0xFFFDE047),
              onTap: onSurvivalItalian,
            ),
          ],
        ),
        SizedBox(height: 9.w),
        HomeWideTile(
          title: 'career_tracks'.tr,
          titleColor: const Color(0xFF0C4A6E),
          icon: Icons.business_center_rounded,
          iconColors: const <Color>[Color(0xFF0EA5E9), Color(0xFF2563EB)],
          colors: const <Color>[Color(0xFFE0F2FE), Color(0xFFEFF6FF)],
          edgeColor: const Color(0xFFBAE6FD),
          arrow: const HomeRoundArrow(
            color: Color(0xFF0369A1),
            borderColor: Color(0xFFBAE6FD),
            size: 32,
          ),
          onTap: onCareerTracks,
        ),
        SizedBox(height: 9.w),
        _TileRow(tiles: examTiles),
      ],
    );
  }
}

class _TileRow extends StatelessWidget {
  const _TileRow({required this.tiles});

  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    // Keeps the tiles equally tall when only one title needs two lines.
    return IntrinsicHeight(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: <Widget>[
          for (int index = 0; index < tiles.length; index++) ...<Widget>[
            if (index > 0) SizedBox(width: 12.w),
            Expanded(child: tiles[index]),
          ],
        ],
      ),
    );
  }
}
