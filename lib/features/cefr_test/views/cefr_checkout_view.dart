import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../cefr_style.dart';
import '../controllers/cefr_test_controller.dart';
import '../models/cefr_models.dart';
import 'cefr_packages_view.dart';
import 'widgets/cefr_common.dart';

/// Checkout summary + payment method picker (static dummy UI, no payments).
class CefrCheckoutView extends StatelessWidget {
  const CefrCheckoutView({super.key});

  @override
  Widget build(BuildContext context) {
    final CefrTestController c = cefrFind(CefrTestController.new);
    return Obx(() {
      final CefrPlan plan = c.selectedPlan;
      final bool q = c.quarterly;
      return CefrScaffold(
        top: CefrTopBar(
          title: 'Checkout',
          trailing: const CefrToneChip(
            'SECURE',
            icon: Icons.lock_rounded,
            size: 9,
            bordered: true,
          ),
        ),
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            _SummaryCard(plan: plan, quarterly: q),
            SizedBox(height: 16.h),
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
                  style: PlText.label(size: 8.5, color: PlColors.mutedText),
                ),
              ],
            ),
            SizedBox(height: 10.h),
            _MethodCard(
              selected: c.payMethod.value == CefrPayMethod.card,
              icon: Icons.credit_card_rounded,
              title: 'Credit or Debit Card',
              subtitle: 'Visa · Mastercard · Amex',
              badge: 'INSTANT',
              onTap: () => c.payMethod.value = CefrPayMethod.card,
              expanded: const _CardFields(),
            ),
            SizedBox(height: 10.h),
            _MethodCard(
              selected: c.payMethod.value == CefrPayMethod.applePay,
              icon: Icons.phone_iphone_rounded,
              title: 'Apple Pay',
              subtitle: 'Express Face ID / Touch ID',
              badge: 'EXPRESS',
              onTap: () => c.payMethod.value = CefrPayMethod.applePay,
            ),
            SizedBox(height: 10.h),
            _MethodCard(
              selected: c.payMethod.value == CefrPayMethod.payPal,
              icon: Icons.account_balance_wallet_rounded,
              title: 'PayPal',
              subtitle: 'Fast checkout with PayPal balance',
              onTap: () => c.payMethod.value = CefrPayMethod.payPal,
            ),
          ],
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PlButton(
              label: 'Pay ${cefrEuro(c.totalDue)}',
              leadingIcon: Icons.lock_rounded,
              onTap: c.completePurchase,
            ),
            SizedBox(height: 6.h),
            Text(
              q
                  ? 'Renews every 3 months · Cancel anytime'
                  : 'Renews monthly · Cancel anytime',
              style: PlText.caption(size: 10),
            ),
          ],
        ),
      );
    });
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({required this.plan, required this.quarterly});

  final CefrPlan plan;
  final bool quarterly;

  @override
  Widget build(BuildContext context) {
    Widget line(String a, String b, {Color? color}) => Padding(
      padding: EdgeInsets.only(bottom: 5.h),
      child: Row(
        children: <Widget>[
          Expanded(
            child: Text(
              a,
              style: PlText.caption(
                size: 10.5,
                color: color ?? PlColors.mutedText,
              ),
            ),
          ),
          Text(
            b,
            style: PlText.body(
              size: 10.5,
              weight: FontWeight.w700,
              color: color ?? PlColors.text,
            ),
          ),
        ],
      ),
    );

    final double total = quarterly ? plan.quarterlyTotal : plan.monthlyPrice;
    return Container(
      padding: EdgeInsets.all(12.w),
      decoration: plChunky(
        fill: CefrColors.paleCard,
        border: PlColors.darkGreen,
        shadow: PlColors.limeShadow,
        radius: 18,
        depth: 4,
        borderWidth: 1.8,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Container(
                width: 36.w,
                height: 36.w,
                decoration: plChunky(
                  fill: PlColors.darkGreen,
                  border: PlColors.darkGreenShadow,
                  shadow: PlColors.darkGreenShadow,
                  radius: 10,
                  depth: 2,
                ),
                child: Icon(
                  Icons.verified_rounded,
                  size: 20.sp,
                  color: PlColors.lime,
                ),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Wrap(
                      spacing: 6.w,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Text(
                          plan.name,
                          style: PlText.body(size: 13, weight: FontWeight.w800),
                        ),
                        CefrToneChip(
                          quarterly ? '3-MONTH · -25%' : 'MONTHLY',
                          tone: CefrTone.yellow,
                          size: 8,
                          bordered: true,
                        ),
                      ],
                    ),
                    Text(
                      quarterly
                          ? '${plan.features.first.label} · Billed every 3 mos'
                          : '${plan.features.first.label} · Billed monthly',
                      style: PlText.caption(
                        size: 10,
                        color: PlColors.darkGreen,
                      ),
                    ),
                  ],
                ),
              ),
              GestureDetector(
                onTap: Get.back,
                child: Text(
                  'Change',
                  style: PlText.label(color: PlColors.darkGreen, size: 10),
                ),
              ),
            ],
          ),
          SizedBox(height: 10.h),
          Row(
            children: <Widget>[
              Expanded(
                child: PlChip(
                  plan.features.first.label,
                  leading: plan.features.first.icon,
                  dense: true,
                ),
              ),
              SizedBox(width: 8.w),
              const Expanded(
                child: PlChip(
                  'Instant CEFR Results',
                  leading: Icons.bolt_rounded,
                  dense: true,
                ),
              ),
            ],
          ),
          Divider(height: 22.h, color: PlColors.paleGreenBorder),
          if (quarterly) ...<Widget>[
            line(
              '${plan.name} (3 months × ${cefrEuro(plan.monthlyPrice)})',
              cefrEuro(plan.quarterlyFull),
            ),
            line(
              '3-Month Savings (25% off)',
              '-${cefrEuro(plan.quarterlySaving)}',
              color: PlColors.red,
            ),
          ] else
            line('${plan.name} (1 month)', cefrEuro(plan.monthlyPrice)),
          line(
            'Instant quota activation',
            'Included',
            color: PlColors.darkGreen,
          ),
          Divider(height: 16.h, color: PlColors.paleGreenBorder),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: <Widget>[
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      'Total due today',
                      style: PlText.body(size: 13, weight: FontWeight.w800),
                    ),
                    Text(
                      quarterly
                          ? '${cefrEuro(plan.quarterlyMonthlyPrice)}/mo · Renews every 3 months'
                          : 'Renews monthly',
                      style: PlText.caption(size: 9.5),
                    ),
                  ],
                ),
              ),
              Text(
                cefrEuro(total),
                style: PlText.title(size: 22, color: PlColors.darkGreen),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MethodCard extends StatelessWidget {
  const _MethodCard({
    required this.selected,
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
    this.badge,
    this.expanded,
  });

  final bool selected;
  final IconData icon;
  final String title;
  final String subtitle;
  final String? badge;
  final VoidCallback onTap;
  final Widget? expanded;

  @override
  Widget build(BuildContext context) {
    return PlPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.all(12.w),
        decoration: plChunky(
          fill: Colors.white,
          border: selected ? PlColors.darkGreen : PlColors.border,
          shadow: selected ? PlColors.limeShadow : PlColors.borderShadow,
          radius: 18,
          borderWidth: selected ? 1.8 : 1.4,
        ),
        child: Column(
          children: <Widget>[
            Row(
              children: <Widget>[
                CefrRadio(selected: selected),
                SizedBox(width: 10.w),
                CefrIconBox(
                  icon,
                  tone: selected ? CefrTone.green : CefrTone.blue,
                  size: 30,
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Text(
                        title,
                        style: PlText.body(size: 12.5, weight: FontWeight.w800),
                      ),
                      Text(subtitle, style: PlText.caption(size: 10)),
                    ],
                  ),
                ),
                if (badge != null)
                  CefrToneChip(
                    badge!,
                    tone: selected ? CefrTone.green : CefrTone.blue,
                    size: 8,
                    bordered: true,
                  ),
              ],
            ),
            if (selected && expanded != null) ...<Widget>[
              Divider(height: 22.h, color: PlColors.track),
              expanded!,
            ],
          ],
        ),
      ),
    );
  }
}

/// Static, pre-filled demo card fields (display only).
class _CardFields extends StatelessWidget {
  const _CardFields();

  @override
  Widget build(BuildContext context) {
    Widget field(String label, String value, {IconData? trailing}) => Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Text(label, style: PlText.label(size: 8.5, color: PlColors.mutedText)),
        SizedBox(height: 4.h),
        Container(
          height: 38.h,
          padding: EdgeInsets.symmetric(horizontal: 12.w),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12.r),
            border: Border.all(color: PlColors.border),
          ),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  value,
                  style: PlText.body(size: 12, weight: FontWeight.w600),
                ),
              ),
              if (trailing != null)
                Icon(trailing, size: 14.sp, color: PlColors.mutedText),
            ],
          ),
        ),
      ],
    );

    return Column(
      children: <Widget>[
        field(
          'CARD NUMBER',
          '•••• •••• •••• 4242',
          trailing: Icons.lock_outline_rounded,
        ),
        SizedBox(height: 10.h),
        Row(
          children: <Widget>[
            Expanded(child: field('EXPIRY', 'MM / YY')),
            SizedBox(width: 10.w),
            Expanded(child: field('CVC', '•••')),
          ],
        ),
      ],
    );
  }
}
