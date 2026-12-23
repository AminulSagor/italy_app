import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';

import '../../../../../core/themes/app_colors.dart';
import '../../../../../core/themes/app_font.dart';
import '../../../../../core/widgets/custom_button.dart';
import '../../../../drawer_features/shop/widgets/app_store_subscription_disclosure.dart';
import '../controllers/pro_checkout_controller.dart';
import '../models/pro_checkout_models.dart';
import '../widgets/pro_checkout_widgets.dart';
import '../widgets/pro_shared_widgets.dart';

class ProCheckoutView extends GetView<ProCheckoutController> {
  final String controllerTag;

  const ProCheckoutView({super.key, required this.controllerTag});

  @override
  String? get tag => controllerTag;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.coursesDetailBg,
      child: SafeArea(
        bottom: false,
        child: Obx(() {
          final ProOrderModel? order = controller.order.value;
          if (order == null) {
            return const Center(
              child: CircularProgressIndicator(color: AppColors.primaryGreen),
            );
          }

          return SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.fromLTRB(24.w, 10.h, 24.w, 66.h),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                ProBackHeader(
                  title: 'gen_checkout'.tr,
                  onBackTap: controller.closeProPage,
                ),
                SizedBox(height: 20.h),
                CheckoutProductCard(
                  courseName: order.courseName,
                  lessonCount: order.lessonCount,
                  plan: order.plan,
                  currency: controller.selectedCurrency.value,
                ),
                SizedBox(height: 10.h),
                Center(
                  child: Text(
                    order.storeProduct.accessType == 'time_limited'
                        ? 'time_limited_course_access'.trParams(<
                            String,
                            String
                          >{'days': order.storeProduct.durationDays.toString()})
                        : 'lifetime_course_access'.tr,
                    style: TextStyle(
                      fontSize: AppFont.font13.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.primaryGreen,
                    ),
                  ),
                ),
                if (Platform.isAndroid) ...<Widget>[
                  SizedBox(height: 24.h),
                  Text(
                    'coupon_code'.tr,
                    style: TextStyle(
                      fontSize: AppFont.font14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.homePrimaryText,
                    ),
                  ),
                  SizedBox(height: 10.h),
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: TextField(
                          controller: controller.couponController,
                          enabled:
                              !controller.isApplyingCoupon.value &&
                              controller.appliedCouponCode.value.isEmpty,
                          textCapitalization: TextCapitalization.characters,
                          autocorrect: false,
                          enableSuggestions: false,
                          maxLength: 80,
                          decoration: InputDecoration(
                            counterText: '',
                            hintText: 'enter_coupon_code'.tr,
                            filled: true,
                            fillColor: AppColors.white,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.r),
                              borderSide: const BorderSide(
                                color: AppColors.modalBorderGrey,
                              ),
                            ),
                            enabledBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.r),
                              borderSide: const BorderSide(
                                color: AppColors.modalBorderGrey,
                              ),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(14.r),
                              borderSide: const BorderSide(
                                color: AppColors.primaryGreen,
                                width: 2,
                              ),
                            ),
                          ),
                          onSubmitted: (_) => controller.applyCoupon(),
                        ),
                      ),
                      SizedBox(width: 10.w),
                      SizedBox(
                        height: 52.h,
                        child: FilledButton(
                          onPressed: controller.isApplyingCoupon.value
                              ? null
                              : controller.appliedCouponCode.value.isNotEmpty
                              ? controller.removeCoupon
                              : controller.applyCoupon,
                          style: FilledButton.styleFrom(
                            backgroundColor: AppColors.primaryGreen,
                            padding: EdgeInsets.symmetric(horizontal: 18.w),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14.r),
                            ),
                          ),
                          child: controller.isApplyingCoupon.value
                              ? const SizedBox.square(
                                  dimension: 18,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AppColors.white,
                                  ),
                                )
                              : Text(
                                  controller.appliedCouponCode.value.isNotEmpty
                                      ? 'remove_coupon'.tr
                                      : 'apply'.tr,
                                ),
                        ),
                      ),
                    ],
                  ),
                  if (controller
                      .appliedCouponCode
                      .value
                      .isNotEmpty) ...<Widget>[
                    SizedBox(height: 8.h),
                    Text(
                      'coupon_applied'.trParams(<String, String>{
                        'code': controller.appliedCouponCode.value,
                      }),
                      style: TextStyle(
                        color: AppColors.primaryGreen,
                        fontSize: AppFont.font12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (controller.isAppStoreOfferCode) ...<Widget>[
                      SizedBox(height: 6.h),
                      Text(
                        'app_store_offer_price_notice'.tr,
                        style: TextStyle(
                          color: AppColors.bodyText,
                          fontSize: AppFont.font11.sp,
                          fontWeight: FontWeight.w600,
                          height: 1.35,
                        ),
                      ),
                    ],
                  ],
                  if (controller.couponError.value.isNotEmpty) ...<Widget>[
                    SizedBox(height: 8.h),
                    Text(
                      controller.couponError.value,
                      style: TextStyle(
                        color: AppColors.notificationRed,
                        fontSize: AppFont.font12.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ],
                if (Platform.isIOS &&
                    controller.hasAvailableAppStoreOffer) ...<Widget>[
                  SizedBox(height: 24.h),
                  Text(
                    'apple_offer_code_title'.tr,
                    style: TextStyle(
                      fontSize: AppFont.font14.sp,
                      fontWeight: FontWeight.w700,
                      color: AppColors.homePrimaryText,
                    ),
                  ),
                  SizedBox(height: 6.h),
                  Text(
                    'apple_offer_code_description'.tr,
                    style: TextStyle(
                      color: AppColors.bodyText,
                      fontSize: AppFont.font11.sp,
                      fontWeight: FontWeight.w600,
                      height: 1.35,
                    ),
                  ),
                  SizedBox(height: 12.h),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton(
                      onPressed: controller.isPurchasing.value
                          ? null
                          : () => controller.redeemAppleOffer(controllerTag),
                      child: Text('redeem_apple_offer'.tr),
                    ),
                  ),
                ],
                SizedBox(height: 30.h),
                Padding(
                  padding: EdgeInsets.only(left: 12.w),
                  child: Text(
                    'payment_method'.tr,
                    style: TextStyle(
                      fontSize: AppFont.font14.sp,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: AppColors.bodyText,
                    ),
                  ),
                ),
                SizedBox(height: 18.h),
                CheckoutPaymentMethodCard(
                  method: Platform.isIOS
                      ? ProPaymentMethod.appStore
                      : ProPaymentMethod.googlePlay,
                  isSelected: true,
                  onTap: () => controller.selectPaymentMethod(
                    Platform.isIOS
                        ? ProPaymentMethod.appStore
                        : ProPaymentMethod.googlePlay,
                  ),
                ),
                if (controller.isAppStoreSubscription) ...<Widget>[
                  SizedBox(height: 24.h),
                  AppStoreSubscriptionDisclosure(
                    title: controller.appStoreSubscriptionTitle,
                    price: controller.appStoreSubscriptionPrice,
                    billingDuration:
                        controller.appStoreSubscriptionBillingDuration,
                    isRestoring: controller.isRestoringSubscription.value,
                    isAutoRenewing: false,
                    onRestore: () =>
                        controller.restoreAppStorePurchase(controllerTag),
                  ),
                ],
                if (Platform.isIOS &&
                    controller.isAppStorePurchase &&
                    !controller.isAppStoreSubscription) ...<Widget>[
                  SizedBox(height: 16.h),
                  Center(
                    child: TextButton.icon(
                      onPressed: controller.isRestoringSubscription.value
                          ? null
                          : () => controller.restoreAppStorePurchase(
                              controllerTag,
                            ),
                      icon: controller.isRestoringSubscription.value
                          ? const SizedBox.square(
                              dimension: 16,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.restore_rounded),
                      label: Text(
                        controller.isRestoringSubscription.value
                            ? 'restoring_purchases'.tr
                            : 'restore_purchases'.tr,
                      ),
                    ),
                  ),
                ],
                if (controller.billingError.value.isNotEmpty) ...<Widget>[
                  SizedBox(height: 26.h),
                  Text(
                    controller.billingError.value,
                    style: TextStyle(
                      color: AppColors.notificationRed,
                      fontSize: AppFont.font12.sp,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                SizedBox(height: 36.h),
                CustomButton.primary(
                  text: controller.hasAppStoreSubscriptionPrice
                      ? 'complete_purchase'.tr
                      : 'loading_app_store_price'.tr,
                  isLoading: controller.isPurchasing.value,
                  onPressed: controller.hasAppStoreSubscriptionPrice
                      ? () => controller.completePurchase(controllerTag)
                      : () {},
                ),
                SizedBox(height: 26.h),
                Center(
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: <Widget>[
                      Icon(Icons.lock, size: 16.w, color: AppColors.bodyText),
                      SizedBox(width: 8.w),
                      Text(
                        'secure_ssl_encryption'.tr,
                        style: TextStyle(
                          fontSize: AppFont.font12.sp,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 1.5,
                          color: AppColors.bodyText,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }
}
