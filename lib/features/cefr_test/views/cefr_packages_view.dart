import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../cefr_style.dart';
import '../controllers/cefr_test_controller.dart';
import '../data/cefr_dummy_data.dart';
import '../models/cefr_models.dart';
import 'widgets/cefr_common.dart';

String cefrEuro(double v) => '€${v.toStringAsFixed(2)}';

/// "Level Test Pro" package selection (Monthly / 3-Month).
class CefrPackagesView extends StatelessWidget {
  const CefrPackagesView({super.key});

  @override
  Widget build(BuildContext context) {
    final CefrTestController c = cefrFind(CefrTestController.new);
    return Obx(() {
      final bool quarterly = c.quarterly;
      final CefrPlan plan = c.selectedPlan;
      return CefrScaffold(
        top: CefrTopBar(
          title: 'Level Test Pro',
          trailing: PlPressable(
            onTap: c.restorePurchases,
            depth: 2,
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 6.h),
              decoration: plChunky(radius: 20, depth: 2),
              child: Text(
                'Restore',
                style: PlText.body(size: 11, weight: FontWeight.w700),
              ),
            ),
          ),
        ),
        body: Column(
          children: <Widget>[
            CefrHeroCard(
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Unlock CEFR Level Tests',
                          style: PlText.title(color: Colors.white, size: 19),
                        ),
                        SizedBox(height: 4.h),
                        Text(
                          'Adaptive placement checks and instant CEFR results, anytime.',
                          style: PlText.caption(
                            color: PlColors.limeSoft,
                            size: 11,
                          ),
                        ),
                      ],
                    ),
                  ),
                  SizedBox(width: 10.w),
                  const CefrYellowBadge(),
                ],
              ),
            ),
            SizedBox(height: 14.h),
            _BillingToggle(controller: c),
            if (quarterly) ...<Widget>[
              SizedBox(height: 10.h),
              Container(
                width: double.infinity,
                padding: EdgeInsets.symmetric(vertical: 6.h, horizontal: 10.w),
                decoration: BoxDecoration(
                  color: CefrColors.yellowSoft,
                  borderRadius: BorderRadius.circular(20.r),
                  border: Border.all(color: CefrColors.yellow),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: <Widget>[
                    Icon(
                      Icons.savings_rounded,
                      size: 13.sp,
                      color: PlColors.brown,
                    ),
                    SizedBox(width: 4.w),
                    Flexible(
                      child: Text(
                        '3-Month Tier Active · Save up to €15.00 vs monthly',
                        overflow: TextOverflow.ellipsis,
                        style: PlText.label(color: PlColors.brown, size: 9.5),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            SizedBox(height: 12.h),
            for (final CefrPlan p in CefrDummyData.plans)
              Padding(
                padding: EdgeInsets.only(bottom: 10.h),
                child: _PlanCard(
                  plan: p,
                  selected: p.id == c.selectedPlanId.value,
                  quarterly: quarterly,
                  onTap: () => c.selectPlan(p.id),
                ),
              ),
          ],
        ),
        bottom: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            PlButton(
              label: quarterly
                  ? 'Start 3-Month ${plan.name} · ${cefrEuro(plan.quarterlyTotal)}'
                  : 'Upgrade to ${plan.name} · ${cefrEuro(plan.monthlyPrice)}/mo',
              onTap: c.openCheckout,
            ),
            SizedBox(height: 6.h),
            Text(
              quarterly
                  ? 'Billed every 3 months · Cancel anytime'
                  : 'Cancel anytime · Instant activation',
              style: PlText.caption(size: 10),
            ),
          ],
        ),
      );
    });
  }
}

class _BillingToggle extends StatelessWidget {
  const _BillingToggle({required this.controller});

  final CefrTestController controller;

  @override
  Widget build(BuildContext context) {
    Widget seg(CefrBilling b, String label, {Widget? extra}) {
      final bool on = controller.billing.value == b;
      return Expanded(
        child: GestureDetector(
          onTap: () => controller.setBilling(b),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 160),
            height: 34.h,
            decoration: BoxDecoration(
              color: on ? Colors.white : Colors.transparent,
              borderRadius: BorderRadius.circular(20.r),
              border: on ? Border.all(color: PlColors.border) : null,
              boxShadow: on
                  ? <BoxShadow>[
                      BoxShadow(
                        color: PlColors.borderShadow,
                        offset: Offset(0, 2.h),
                      ),
                    ]
                  : null,
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  label,
                  style: PlText.body(
                    size: 11.5,
                    weight: on ? FontWeight.w800 : FontWeight.w600,
                    color: on ? PlColors.text : PlColors.mutedText,
                  ),
                ),
                if (extra != null) ...<Widget>[SizedBox(width: 6.w), extra],
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: EdgeInsets.all(3.w),
      decoration: BoxDecoration(
        color: PlColors.chip,
        borderRadius: BorderRadius.circular(22.r),
        border: Border.all(color: PlColors.border),
      ),
      child: Row(
        children: <Widget>[
          seg(CefrBilling.monthly, 'Monthly'),
          seg(
            CefrBilling.quarterly,
            '3-Month',
            extra: Container(
              padding: EdgeInsets.symmetric(horizontal: 5.w, vertical: 1.h),
              decoration: BoxDecoration(
                color: controller.quarterly
                    ? PlColors.darkGreen
                    : PlColors.paleGreen,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: Text(
                '-25%',
                style: PlText.label(
                  size: 8.5,
                  color: controller.quarterly
                      ? PlColors.lime
                      : PlColors.darkGreen,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.quarterly,
    required this.onTap,
  });

  final CefrPlan plan;
  final bool selected;
  final bool quarterly;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final double price = quarterly
        ? plan.quarterlyMonthlyPrice
        : plan.monthlyPrice;
    return PlPressable(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 160),
        padding: EdgeInsets.all(12.w),
        decoration: plChunky(
          fill: selected ? CefrColors.paleCard : Colors.white,
          border: selected ? PlColors.darkGreen : PlColors.border,
          shadow: selected ? PlColors.darkGreen : PlColors.borderShadow,
          radius: 18,
          depth: 4,
          borderWidth: selected ? 1.8 : 1.4,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                _Radio(selected: selected),
                SizedBox(width: 8.w),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: <Widget>[
                      Wrap(
                        spacing: 6.w,
                        runSpacing: 4.h,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: <Widget>[
                          Text(
                            plan.name,
                            style: PlText.body(
                              size: 13,
                              weight: FontWeight.w800,
                            ),
                          ),
                          if (plan.bestValue)
                            const CefrToneChip(
                              'BEST VALUE',
                              tone: CefrTone.yellow,
                              size: 8,
                              bordered: true,
                            ),
                        ],
                      ),
                      SizedBox(height: 5.h),
                      CefrToneChip(
                        quarterly ? plan.quarterlyQuota : plan.quota,
                        tone: plan.quotaTone,
                        size: 8,
                        bordered: true,
                      ),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: <Widget>[
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: <Widget>[
                        if (quarterly) ...<Widget>[
                          Text(
                            cefrEuro(plan.monthlyPrice),
                            style: PlText.caption(
                              size: 9.5,
                            ).copyWith(decoration: TextDecoration.lineThrough),
                          ),
                          SizedBox(width: 4.w),
                        ],
                        Text(cefrEuro(price), style: PlText.title(size: 17)),
                        Text('/mo', style: PlText.caption(size: 10)),
                      ],
                    ),
                    Text(
                      quarterly
                          ? 'Save ${cefrEuro(plan.monthlySaving)} · ${cefrEuro(plan.quarterlyTotal)} / 3 mos'
                          : 'Billed monthly',
                      style: PlText.caption(
                        size: 9,
                        color: quarterly ? PlColors.red : PlColors.mutedText,
                      ),
                    ),
                  ],
                ),
              ],
            ),
            SizedBox(height: 10.h),
            Row(
              children: <Widget>[
                for (int i = 0; i < plan.features.length; i++) ...<Widget>[
                  if (i > 0) SizedBox(width: 8.w),
                  Expanded(
                    child: Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 10.w,
                        vertical: 8.h,
                      ),
                      decoration: BoxDecoration(
                        color: selected ? Colors.white : PlColors.chip,
                        borderRadius: BorderRadius.circular(20.r),
                        border: Border.all(
                          color: selected
                              ? PlColors.paleGreenBorder
                              : PlColors.border,
                        ),
                      ),
                      child: Row(
                        children: <Widget>[
                          Icon(
                            plan.features[i].icon,
                            size: 13.sp,
                            color: PlColors.darkGreen,
                          ),
                          SizedBox(width: 6.w),
                          Flexible(
                            child: Text(
                              plan.features[i].label,
                              overflow: TextOverflow.ellipsis,
                              style: PlText.body(
                                size: 10.5,
                                weight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({super.key, required this.selected});

  final bool selected;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 18.w,
      height: 18.w,
      margin: EdgeInsets.only(top: 1.h),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(
          color: selected ? PlColors.darkGreen : PlColors.faintText,
          width: 1.6,
        ),
        color: Colors.white,
      ),
      padding: EdgeInsets.all(3.w),
      child: selected
          ? const DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: PlColors.darkGreen,
              ),
            )
          : null,
    );
  }
}

class CefrRadio extends _Radio {
  const CefrRadio({super.key, required super.selected});
}
