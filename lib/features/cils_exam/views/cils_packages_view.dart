import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../controllers/cils_exam_controller.dart';
import 'widgets/cils_common.dart';

String cilsEuro(double v) => '€${v.toStringAsFixed(2)}';

/// "Pro Pass — Package Selection" with the test credit slider.
class CilsPackagesView extends StatelessWidget {
  const CilsPackagesView({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    return CefrScaffold(
      top: CefrTopBar(
        title: 'Pro Pass Packages',
        trailing: GestureDetector(
          onTap: c.restorePurchases,
          child: Container(
            padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(20.r),
              border: Border.all(color: PlColors.border, width: 1.2),
            ),
            child: Text(
              'Restore',
              style: PlText.body(size: 11, weight: FontWeight.w700),
            ),
          ),
        ),
      ),
      body: Obx(() {
        final int n = c.credits.value;
        return Column(
          children: <Widget>[
            CefrHeroCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Unlock CILS Pro Pass',
                          style: PlText.title(color: Colors.white, size: 18),
                        ),
                        SizedBox(height: 6.h),
                        Text(
                          'Choose your lifetime exam quota and expert feedback tier.',
                          style: PlText.body(size: 11, color: Colors.white),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  const CefrYellowBadge(icon: Icons.verified_rounded, size: 38),
                ],
              ),
            ),
            SizedBox(height: 10.h),
            Container(
              width: double.infinity,
              padding: EdgeInsets.symmetric(vertical: 5.h),
              decoration: BoxDecoration(
                color: PlColors.paleGreen,
                borderRadius: BorderRadius.circular(20.r),
                border: Border.all(color: PlColors.paleGreenBorder),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.all_inclusive_rounded,
                    size: 12.sp,
                    color: PlColors.darkGreen,
                  ),
                  SizedBox(width: 4.w),
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Text(
                        'One Time Purchase · Credits Never Expire',
                        style: PlText.body(
                          size: 10,
                          weight: FontWeight.w700,
                          color: PlColors.darkGreen,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 12.h),
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: plChunky(
                fill: CefrColors.paleCard,
                border: PlColors.darkGreen,
                shadow: PlColors.limeShadow,
                radius: 20,
                depth: 4,
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'CILS Pro Pass',
                              style: PlText.body(
                                size: 13,
                                weight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 4.h),
                            const CefrToneChip(
                              'SAVE 28%',
                              tone: CefrTone.yellow,
                              size: 8,
                            ),
                            SizedBox(height: 4.h),
                            CefrToneChip('$n CREDITS', size: 8, bordered: true),
                          ],
                        ),
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              Text(
                                cilsEuro(c.fullPrice),
                                style: PlText.caption(size: 10).copyWith(
                                  decoration: TextDecoration.lineThrough,
                                ),
                              ),
                              SizedBox(width: 4.w),
                              Text(
                                cilsEuro(c.price),
                                style: PlText.title(
                                  size: 18,
                                  color: PlColors.darkGreen,
                                ),
                              ),
                            ],
                          ),
                          Text(
                            '${cilsEuro(CilsExamController.unitPrice)} / test',
                            style: PlText.caption(
                              size: 10,
                              color: PlColors.darkGreen,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  SizedBox(height: 12.h),
                  Container(
                    padding: EdgeInsets.all(10.w),
                    decoration: plChunky(radius: 14, depth: 2),
                    child: Column(
                      children: <Widget>[
                        Row(
                          children: <Widget>[
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'Select Test Credits',
                                    style: PlText.body(
                                      size: 11,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                  Text(
                                    'Slide or enter 1 to 50',
                                    style: PlText.caption(size: 9.5),
                                  ),
                                ],
                              ),
                            ),
                            _StepButton(
                              Icons.remove_rounded,
                              () => c.setCredits(n - 1),
                            ),
                            SizedBox(width: 5.w),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(20.r),
                                border: Border.all(
                                  color: PlColors.darkGreen,
                                  width: 1.4,
                                ),
                              ),
                              child: Row(
                                children: <Widget>[
                                  Text(
                                    '$n',
                                    style: PlText.body(
                                      size: 12,
                                      weight: FontWeight.w800,
                                    ),
                                  ),
                                  SizedBox(width: 5.w),
                                  const CefrToneChip('credits', size: 8),
                                ],
                              ),
                            ),
                            SizedBox(width: 5.w),
                            _StepButton(
                              Icons.add_rounded,
                              () => c.setCredits(n + 1),
                            ),
                          ],
                        ),
                        SliderTheme(
                          data: SliderTheme.of(context).copyWith(
                            activeTrackColor: PlColors.darkGreen,
                            inactiveTrackColor: PlColors.track,
                            thumbColor: CefrColors.yellow,
                            overlayColor: CefrColors.yellow.withValues(
                              alpha: 0.2,
                            ),
                            trackHeight: 6.h,
                          ),
                          child: Slider(
                            value: n.toDouble(),
                            min: 1,
                            max: 50,
                            onChanged: (double v) => c.setCredits(v.round()),
                          ),
                        ),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: <Widget>[
                            for (final String t in <String>[
                              '1',
                              '5',
                              '10',
                              '15',
                              '20',
                              '50+',
                            ])
                              Text(t, style: PlText.caption(size: 9)),
                          ],
                        ),
                      ],
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: _Feature(
                          Icons.fact_check_rounded,
                          '$n CILS Tests',
                        ),
                      ),
                      SizedBox(width: 8.w),
                      const Expanded(
                        child: _Feature(
                          Icons.all_inclusive_rounded,
                          'Valid Forever',
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        );
      }),
      bottom: Obx(
        () => PlButton(
          label: 'Continue with Pro Pass · ${cilsEuro(c.price)}',
          onTap: c.openCheckout,
        ),
      ),
    );
  }
}

class _StepButton extends StatelessWidget {
  const _StepButton(this.icon, this.onTap);

  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 24.w,
        height: 24.w,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: Colors.white,
          border: Border.all(color: PlColors.border, width: 1.2),
        ),
        child: Icon(icon, size: 14.sp, color: PlColors.text),
      ),
    );
  }
}

class _Feature extends StatelessWidget {
  const _Feature(this.icon, this.text);

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 8.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20.r),
        border: Border.all(color: PlColors.border, width: 1.2),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Icon(icon, size: 13.sp, color: PlColors.darkGreen),
          SizedBox(width: 5.w),
          Flexible(
            child: Text(
              text,
              overflow: TextOverflow.ellipsis,
              style: PlText.body(size: 10.5, weight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Pro Pass — Checkout" (display-only payment fields).
class CilsCheckoutView extends StatelessWidget {
  const CilsCheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final CilsExamController c = cilsCtrl();
    return CefrScaffold(
      top: const CefrTopBar(
        title: 'Checkout',
        trailing: CefrToneChip(
          'SECURE',
          icon: Icons.lock_rounded,
          size: 8.5,
          bordered: true,
        ),
      ),
      body: Obx(() {
        final int pay = c.payMethod.value;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              padding: EdgeInsets.all(12.w),
              decoration: plChunky(
                fill: CefrColors.paleCard,
                border: PlColors.darkGreen,
                shadow: PlColors.limeShadow,
                radius: 18,
              ),
              child: Column(
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Container(
                        width: 32.w,
                        height: 32.w,
                        decoration: BoxDecoration(
                          color: PlColors.darkGreen,
                          borderRadius: BorderRadius.circular(10.r),
                        ),
                        child: Icon(
                          Icons.verified_rounded,
                          size: 18.sp,
                          color: PlColors.lime,
                        ),
                      ),
                      SizedBox(width: 8.w),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              'CILS Pro Pass',
                              style: PlText.body(
                                size: 13,
                                weight: FontWeight.w800,
                              ),
                            ),
                            SizedBox(height: 3.h),
                            Row(
                              children: <Widget>[
                                CefrToneChip(
                                  '${c.credits.value} CREDITS',
                                  size: 7.5,
                                  bordered: true,
                                ),
                                SizedBox(width: 4.w),
                                const CefrToneChip(
                                  'SAVE 28%',
                                  tone: CefrTone.yellow,
                                  size: 7.5,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                      GestureDetector(
                        onTap: Get.back,
                        child: Text(
                          'Change',
                          style: PlText.body(
                            size: 11,
                            weight: FontWeight.w700,
                            color: PlColors.darkGreen,
                          ).copyWith(decoration: TextDecoration.underline),
                        ),
                      ),
                    ],
                  ),
                  Divider(height: 18.h, color: PlColors.paleGreenBorder),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              '${c.credits.value} CILS Checks · Valid Forever',
                              style: PlText.body(
                                size: 10.5,
                                weight: FontWeight.w600,
                              ),
                            ),
                            Text(
                              '${cilsEuro(CilsExamController.unitPrice)} / test · One-time payment',
                              style: PlText.caption(size: 9.5),
                            ),
                          ],
                        ),
                      ),
                      Text(
                        cilsEuro(c.fullPrice),
                        style: PlText.caption(
                          size: 10,
                        ).copyWith(decoration: TextDecoration.lineThrough),
                      ),
                      SizedBox(width: 4.w),
                      Text(cilsEuro(c.price), style: PlText.title(size: 18)),
                    ],
                  ),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            Row(
              children: <Widget>[
                Expanded(
                  child: Text(
                    'Payment method',
                    style: PlText.body(size: 13, weight: FontWeight.w800),
                  ),
                ),
                Icon(
                  Icons.verified_user_rounded,
                  size: 12.sp,
                  color: PlColors.darkGreen,
                ),
                SizedBox(width: 3.w),
                Text(
                  'ENCRYPTED',
                  style: PlText.label(color: PlColors.darkGreen, size: 8),
                ),
              ],
            ),
            SizedBox(height: 8.h),
            _PayTile(
              selected: pay == 0,
              icon: Icons.credit_card_rounded,
              title: 'Credit or Debit Card',
              subtitle: 'Visa · Mastercard · Amex',
              badge: 'INSTANT',
              onTap: () => c.payMethod.value = 0,
              child: pay == 0 ? const _CardFields() : null,
            ),
            _PayTile(
              selected: pay == 1,
              icon: Icons.phone_iphone_rounded,
              title: 'Apple Pay',
              subtitle: 'Express Face ID / Touch ID',
              badge: 'EXPRESS',
              onTap: () => c.payMethod.value = 1,
            ),
            _PayTile(
              selected: pay == 2,
              icon: Icons.account_balance_wallet_rounded,
              title: 'PayPal',
              subtitle: 'Fast checkout with PayPal balance',
              onTap: () => c.payMethod.value = 2,
            ),
          ],
        );
      }),
      bottom: Obx(
        () => Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PlButton(
              label: 'Pay ${cilsEuro(c.price)}',
              icon: null,
              leadingIcon: Icons.lock_rounded,
              onTap: c.completePurchase,
            ),
            SizedBox(height: 6.h),
            Text(
              'Encrypted payment · Cancel anytime · Official CILS fee not included',
              textAlign: TextAlign.center,
              style: PlText.caption(size: 9.5),
            ),
          ],
        ),
      ),
    );
  }
}

class _PayTile extends StatelessWidget {
  const _PayTile({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.child,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: CefrSelectTile(
        selected: selected,
        onTap: onTap,
        radius: 16,
        padding: EdgeInsets.all(10.w),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                Icon(
                  selected
                      ? Icons.radio_button_checked_rounded
                      : Icons.radio_button_off_rounded,
                  size: 18.sp,
                  color: selected ? PlColors.darkGreen : PlColors.faintText,
                ),
                SizedBox(width: 8.w),
                Container(
                  width: 26.w,
                  height: 26.w,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8.r),
                    border: Border.all(color: PlColors.border),
                  ),
                  child: Icon(icon, size: 14.sp, color: PlColors.darkGreen),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: PlText.body(size: 12, weight: FontWeight.w800),
                      ),
                      Text(subtitle, style: PlText.caption(size: 9.5)),
                    ],
                  ),
                ),
                if (badge != null)
                  CefrToneChip(badge!, size: 7.5, bordered: true),
              ],
            ),
            if (child != null) ...<Widget>[SizedBox(height: 10.h), child!],
          ],
        ),
      ),
    );
  }
}

class _CardFields extends StatelessWidget {
  const _CardFields();

  Widget _field(String label, String value, {IconData? icon}) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: <Widget>[
      Text(label, style: PlText.label(color: PlColors.mutedText, size: 8)),
      SizedBox(height: 4.h),
      Container(
        height: 36.h,
        padding: EdgeInsets.symmetric(horizontal: 10.w),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: PlColors.border, width: 1.2),
        ),
        child: Row(
          children: <Widget>[
            Expanded(child: Text(value, style: PlText.body(size: 12))),
            if (icon != null)
              Icon(icon, size: 14.sp, color: PlColors.mutedText),
          ],
        ),
      ),
    ],
  );

  @override
  Widget build(BuildContext context) {
    return Column(
      children: <Widget>[
        _field(
          'CARD NUMBER',
          '4242 •••• •••• 4242',
          icon: Icons.lock_outline_rounded,
        ),
        SizedBox(height: 8.h),
        Row(
          children: <Widget>[
            Expanded(child: _field('EXPIRY', '09 / 28')),
            SizedBox(width: 8.w),
            Expanded(child: _field('CVC', '•••')),
          ],
        ),
      ],
    );
  }
}
