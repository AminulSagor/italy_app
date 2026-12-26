import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import 'native_bottom_inset.dart';
import 'redesign_surface.dart';

/// Header for the redesigned Home. [AppHomeTopBar] remains the fallback.
class AppRedesignTopBar extends StatelessWidget {
  const AppRedesignTopBar({
    required this.greeting,
    required this.userName,
    required this.streakLabel,
    required this.showNotificationDot,
    required this.messageCount,
    required this.onNotificationTap,
    required this.onMessageTap,
    required this.onProfileTap,
    this.avatarUrl,
    this.gradient,
    super.key,
  });

  final String greeting;
  final String userName;
  final String streakLabel;
  final String? avatarUrl;
  final bool showNotificationDot;
  final int messageCount;
  final VoidCallback onNotificationTap;
  final VoidCallback onMessageTap;
  final VoidCallback onProfileTap;

  /// Replaces the plain background on pages with their own header color.
  final Gradient? gradient;

  @override
  Widget build(BuildContext context) {
    final String name = userName.isEmpty ? '—' : userName;

    return Material(
      color: RedesignColors.background,
      child: Ink(
        decoration: BoxDecoration(gradient: gradient),
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(left: 22.w, right: 14.w),
            child: Row(
              children: <Widget>[
                _Avatar(
                  avatarUrl: avatarUrl,
                  streakLabel: streakLabel,
                  onTap: onProfileTap,
                ),
                SizedBox(width: 9.w),
                Expanded(
                  // The bar has a fixed height, so large text shrinks to fit.
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: ConstrainedBox(
                      constraints: BoxConstraints(maxWidth: 190.w),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Text(
                            '$greeting,',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.sp,
                              height: 1.35,
                              fontWeight: FontWeight.w400,
                              color: RedesignColors.mutedText,
                            ),
                          ),
                          Text(
                            '${'home_greeting'.trParams(<String, String>{'name': name})}!',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 18.sp,
                              height: 1.4,
                              letterSpacing: -0.4,
                              fontWeight: FontWeight.w700,
                              color: const Color(0xFF3B7A12),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                _HeaderIcon(
                  icon: Icons.notifications_none_sharp,
                  label: 'notifications'.tr,
                  onTap: onNotificationTap,
                  badge: showNotificationDot
                      ? Container(
                          width: 9.w,
                          height: 9.w,
                          decoration: const BoxDecoration(
                            color: Color(0xFFBA0C2F),
                            shape: BoxShape.circle,
                          ),
                        )
                      : null,
                ),
                SizedBox(width: 12.w),
                _HeaderIcon(
                  icon: Icons.chat_bubble_outline_sharp,
                  label: 'messages'.tr,
                  onTap: onMessageTap,
                  badge: messageCount > 0
                      ? Container(
                          constraints: BoxConstraints(minWidth: 17.w),
                          height: 17.w,
                          padding: EdgeInsets.symmetric(horizontal: 4.w),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: const Color(0xFFB02500),
                            borderRadius: BorderRadius.circular(100.w),
                          ),
                          child: Text(
                            messageCount > 99 ? '99+' : '$messageCount',
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              fontSize: 10.sp,
                              height: 1,
                              fontWeight: FontWeight.w700,
                              color: Colors.white,
                            ),
                          ),
                        )
                      : null,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Avatar extends StatelessWidget {
  const _Avatar({
    required this.avatarUrl,
    required this.streakLabel,
    required this.onTap,
  });

  final String? avatarUrl;
  final String streakLabel;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final Uri? uri = Uri.tryParse(avatarUrl?.trim() ?? '');
    final bool hasAvatar =
        uri != null && (uri.scheme == 'https' || uri.scheme == 'http');
    final Widget fallback = Icon(
      Icons.person_rounded,
      size: 26.w,
      color: RedesignColors.green,
    );

    return Semantics(
      button: true,
      label: 'profile'.tr,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: SizedBox(
          width: 55.w,
          height: 54.w,
          child: Stack(
            children: <Widget>[
              Positioned(
                left: 2.w,
                top: 2.w,
                child: Container(
                  width: 48.w,
                  height: 48.w,
                  padding: EdgeInsets.all(4.w),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: const LinearGradient(
                      begin: Alignment.topRight,
                      end: Alignment.bottomLeft,
                      colors: <Color>[Color(0xFF2F7A0A), Color(0xFF7BEF3D)],
                    ),
                    boxShadow: <BoxShadow>[
                      BoxShadow(
                        color: RedesignColors.lime.withValues(alpha: 0.4),
                        blurRadius: 10.w,
                      ),
                    ],
                  ),
                  child: Container(
                    padding: EdgeInsets.all(2.w),
                    decoration: const BoxDecoration(
                      color: Colors.white,
                      shape: BoxShape.circle,
                    ),
                    child: ClipOval(
                      child: hasAvatar
                          ? Image.network(
                              uri.toString(),
                              fit: BoxFit.cover,
                              errorBuilder: (_, _, _) => fallback,
                            )
                          : fallback,
                    ),
                  ),
                ),
              ),
              Positioned(
                right: 0,
                bottom: 1.w,
                child: Container(
                  height: 19.w,
                  constraints: BoxConstraints(minWidth: 28.w),
                  padding: EdgeInsets.symmetric(horizontal: 5.w),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: RedesignColors.lime,
                    borderRadius: BorderRadius.circular(100.w),
                    border: Border.all(color: RedesignColors.background),
                  ),
                  child: Text(
                    streakLabel,
                    textScaler: TextScaler.noScaling,
                    style: TextStyle(
                      fontSize: 10.sp,
                      height: 1,
                      fontWeight: FontWeight.w700,
                      color: RedesignColors.darkGreen,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _HeaderIcon extends StatelessWidget {
  const _HeaderIcon({
    required this.icon,
    required this.label,
    required this.onTap,
    this.badge,
  });

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      onPressed: onTap,
      tooltip: label,
      padding: EdgeInsets.zero,
      constraints: BoxConstraints.tightFor(width: 48.w, height: 48.w),
      icon: SizedBox(
        width: 36.w,
        height: 36.w,
        child: Stack(
          alignment: Alignment.center,
          clipBehavior: Clip.none,
          children: <Widget>[
            Icon(icon, size: 30.w, color: const Color(0xFF3B7A12)),
            if (badge != null) Positioned(top: 2.w, right: 1.w, child: badge!),
          ],
        ),
      ),
    );
  }
}

/// Bottom bar for the redesign. It keeps all five existing tabs in order.
class AppRedesignBottomBar extends StatelessWidget {
  const AppRedesignBottomBar({
    required this.selectedIndex,
    required this.onTap,
    super.key,
  });

  final int selectedIndex;
  final ValueChanged<int> onTap;

  /// Each item keeps its shell tab index. Tab 2 (AI Tutor) has no icon here.
  static const List<(int, IconData, String)> _items = <(int, IconData, String)>[
    (0, Icons.home_rounded, 'home'),
    (1, Icons.assignment_outlined, 'courses'),
    (3, Icons.emoji_events_outlined, 'progress'),
    (4, Icons.business_center_outlined, 'gen_cv'),
  ];

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: RedesignColors.background,
      child: NativeBottomInset(
        additionalBottom: 12,
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.w),
          child: Container(
            height: 58.w,
            padding: EdgeInsets.symmetric(horizontal: 10.w),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(29.w),
              border: Border.all(color: const Color(0xFFE3E6DE)),
              boxShadow: <BoxShadow>[
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.06),
                  blurRadius: 20.w,
                  offset: Offset(0, 8.w),
                ),
              ],
            ),
            child: Row(
              children: <Widget>[
                for (final (int index, IconData icon, String label) in _items)
                  Expanded(
                    child: Semantics(
                      button: true,
                      selected: index == selectedIndex,
                      label: label.tr,
                      child: GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => onTap(index),
                        child: Center(
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 180),
                            width: 54.w,
                            height: 40.w,
                            decoration: BoxDecoration(
                              color: index == selectedIndex
                                  ? RedesignColors.softLime
                                  : RedesignColors.softLime.withValues(
                                      alpha: 0,
                                    ),
                              borderRadius: BorderRadius.circular(20.w),
                            ),
                            child: Icon(
                              icon,
                              size: 24.w,
                              color: index == selectedIndex
                                  ? RedesignColors.darkGreen
                                  : RedesignColors.mutedText,
                            ),
                          ),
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
}
