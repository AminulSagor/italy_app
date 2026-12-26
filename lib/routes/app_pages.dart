import 'package:get/get.dart';

import '../core/bootstrap/app_bootstrap_controller.dart';
import '../core/bootstrap/app_bootstrap_view.dart';
import '../core/models/account_restriction_details.dart';
import '../core/services/course_purchase_recovery_service.dart';
import '../core/services/storage_service.dart';
import '../core/widgets/navbar_and_appbar_wrapper/navbar_and_appbar_wrapper_controller.dart';
import '../core/widgets/navbar_and_appbar_wrapper/navbar_and_appbar_wrapper_view.dart';
import '../features/auth/sub_features/Signup/controllers/signup_controller.dart';
import '../features/auth/sub_features/Signup/views/OTP_view.dart';
import '../features/auth/sub_features/Signup/views/account_created.dart';
import '../features/auth/sub_features/Signup/views/signup_view.dart';
import '../features/auth/sub_features/forgot_password/controllers/forgot_password_controller.dart';
import '../features/auth/sub_features/forgot_password/views/forgot_password_otp_view.dart';
import '../features/auth/sub_features/forgot_password/views/forgot_password_view.dart';
import '../features/auth/sub_features/forgot_password/views/password_changed_view.dart';
import '../features/auth/sub_features/forgot_password/views/reset_password_view.dart';
import '../features/auth/sub_features/login/controllers/login_controller.dart';
import '../features/auth/sub_features/login/views/login_view.dart';
import '../features/courses/controllers/course_detail_controller.dart';
import '../features/courses/controllers/course_certificate_controller.dart';
import '../features/courses/controllers/courses_controller.dart';
import '../features/courses/models/course_models.dart';
import '../features/courses/services/course_catalog_api_service.dart';
import '../features/courses/services/courses_api_service.dart';
import '../features/courses/services/course_device_access_service.dart';
import '../features/courses/services/course_certificate_api_service.dart';
import '../features/courses/sub_features/chapter_detail/controllers/chapter_detail_controller.dart';
import '../features/courses/sub_features/chapter_detail/services/chapter_detail_api_service.dart';
import '../features/courses/sub_features/chapter_detail/views/chapter_detail_view.dart';
import '../features/courses/sub_features/final_exam/controllers/final_exam_controller.dart';
import '../features/courses/sub_features/final_exam/services/final_exam_api_service.dart';
import '../features/courses/sub_features/final_exam/views/final_exam_listening_view.dart';
import '../features/courses/sub_features/final_exam/views/final_exam_overview_view.dart';
import '../features/courses/sub_features/final_exam/views/final_exam_result_view.dart';
import '../features/courses/sub_features/final_exam/views/final_exam_speaking_view.dart';
import '../features/courses/sub_features/final_exam/views/final_exam_success_view.dart';
import '../features/courses/sub_features/final_exam/views/final_exam_writing_view.dart';
import '../features/courses/sub_features/pro_checkout/controllers/pro_checkout_controller.dart';
import '../features/courses/sub_features/pro_checkout/services/course_google_play_billing_service.dart';
import '../features/courses/sub_features/pro_checkout/services/pro_checkout_api_service.dart';
import '../features/courses/sub_features/pro_checkout/views/pro_checkout_view.dart';
import '../features/courses/sub_features/pro_checkout/views/pro_order_summary_view.dart';
import '../features/courses/sub_features/pro_checkout/views/pro_purchase_success_view.dart';
import '../features/courses/sub_features/quiz/controllers/quiz_controller.dart';
import '../features/courses/sub_features/quiz/services/quiz_api_service.dart';
import '../features/courses/sub_features/quiz/services/quiz_mock_service.dart';
import '../features/courses/sub_features/quiz/views/quiz_completion_view.dart';
import '../features/courses/sub_features/quiz/views/quiz_review_answers_view.dart';
import '../features/courses/sub_features/quiz/views/quiz_view.dart';
import '../features/courses/sub_features/vocabulary/controllers/vocabulary_controller.dart';
import '../features/courses/sub_features/vocabulary/services/vocabulary_api_service.dart';
import '../features/courses/sub_features/vocabulary/views/vocabulary_view.dart';
import '../features/courses/views/course_detail_view.dart';
import '../features/courses/views/course_certificate_view.dart';
import '../features/home/controllers/home_controller.dart';
import '../features/home/services/home_api_service.dart';
import '../features/home/services/home_dashboard_cache_service.dart';
import '../features/home/views/home_view.dart';
import '../features/messages/controllers/messages_controller.dart';
import '../features/messages/services/messages_service.dart';
import '../features/messages/views/messages_view.dart';
import '../features/notifications/services/notifications_api_service.dart';
import '../features/notifications/views/error_states/account_suspended.dart';
import '../features/practice_hub/services/italian_tts_service.dart';
import '../features/practice_hub/services/job_sentences_api_service.dart';
import '../features/practice_hub/sub_features/course_catalog/controllers/course_catalog_controller.dart';
import '../features/practice_hub/sub_features/course_catalog/views/course_catalog_view.dart';
import '../core/services/api_client.dart';
import '../core/controllers/user_session_controller.dart';
import '../core/services/learning_activity_api_service.dart';
import '../core/services/auth_service.dart';
import '../core/services/token_service.dart';
import '../features/messages/services/chat_socket_service.dart';
import '../features/messages/services/presence_service.dart';
import '../features/splash/splash_view.dart';
import '../features/splash/splash_controller.dart';
import '../features/webinar/controllers/webinar_controller.dart';
import '../features/webinar/services/webinar_agora_service.dart';
import '../features/webinar/services/webinar_api_service.dart';
import '../features/webinar/services/webinar_socket_service.dart';
import '../features/webinar/views/webinar_live_view.dart';
import '../features/webinar/views/webinar_view.dart';
import 'app_route_arguments.dart';
import 'app_routes.dart';
import '../features/drawer_features/shop/shop_view.dart';
import '../features/drawer_features/shop/shop_controller.dart';
import '../features/drawer_features/shop/controllers/shop_order_history_controller.dart';
import '../features/drawer_features/shop/services/shop_api_service.dart';
import '../features/drawer_features/shop/refill_ai_credits/views/ai_refill_center_view.dart';
import '../features/drawer_features/shop/refill_ai_credits/views/order_summary_view.dart';
import '../features/drawer_features/shop/refill_ai_credits/views/checkout_view.dart';
import '../features/drawer_features/shop/refill_ai_credits/views/purchase_complete.dart';
import '../features/drawer_features/shop/streak_freeze_store/streak_freeze_store_view.dart';
import '../features/drawer_features/shop/streak_freeze_store/order_summary_view.dart';
import '../features/drawer_features/shop/cv_credit_store/cv_credit_store_view.dart';
import '../features/drawer_features/shop/cv_credit_store/cv_credit_order_summary_view.dart';
import '../features/drawer_features/shop/ad_free_store/ad_free_store_view.dart';
import '../features/drawer_features/shop/order_history/order_history_view.dart';
import '../features/drawer_features/guide/guide_controller.dart';
import '../features/drawer_features/guide/views/guide_view.dart';
import '../features/drawer_features/guide/views/guide_faq_view.dart';
import '../features/drawer_features/rewards/reward_controller.dart';
import '../features/drawer_features/rewards/services/reward_api_service.dart';
import '../features/drawer_features/rewards/views/rewards_view.dart';
import '../features/drawer_features/rewards/views/reward_chest_view.dart';
import '../features/drawer_features/rewards/views/rewards_history_view.dart';
import '../features/drawer_features/rewards/views/reward_details_view.dart';
import '../features/drawer_features/contact/contact_controller.dart';
import '../features/drawer_features/contact/contact_support_view.dart';
import '../features/drawer_features/settings/settings_controller.dart';
import '../features/drawer_features/settings/settings_view.dart';
import '../features/drawer_features/settings/services/user_settings_service.dart';
import '../features/drawer_features/settings/sub_features/views/profile_security_veiw.dart';
import '../features/drawer_features/settings/sub_features/views/profile_photo_view.dart';
import '../features/drawer_features/settings/sub_features/views/change_password_view.dart';
import '../features/drawer_features/settings/sub_features/views/verify_contact_view.dart';
import '../features/drawer_features/settings/sub_features/views/settings_success_view.dart';
import '../features/drawer_features/settings/sub_features/views/delete_account_confirm_view.dart';
import '../features/drawer_features/settings/sub_features/views/privacy_policy_view.dart';
import '../features/drawer_features/settings/sub_features/views/terms_of_service_view.dart';
import '../features/practice_hub/controllers/practice_hub_controller.dart';
import '../features/practice_hub/controllers/job_sentences_controller.dart';
import '../features/practice_hub/models/job_track_models.dart';
import '../features/practice_hub/services/practice_hub_api_service.dart';
import '../features/practice_hub/views/important_verbs/verb_details.dart';
import '../features/practice_hub/views/survival_italian/survival_italian_view.dart';

import '../features/practice_hub/views/job_sentences/job_sentences_view.dart';
import '../features/practice_hub/views/job_sentences/job_details_view.dart';
import '../features/practice_hub/views/daily_challenges/daily_challenges_view.dart';
import '../features/cefr_test/controllers/cefr_test_controller.dart';
import '../features/cefr_test/views/cefr_checkout_view.dart';
import '../features/cefr_test/views/cefr_detailed_results_view.dart';
import '../features/cefr_test/views/cefr_home_view.dart';
import '../features/cefr_test/views/cefr_packages_view.dart';
import '../features/cefr_test/views/cefr_question_view.dart';
import '../features/cefr_test/views/cefr_results_view.dart';
import '../features/cefr_test/views/cefr_speaking_view.dart';
import '../features/cefr_test/views/cefr_test_intro_view.dart';
import '../features/cils_exam/controllers/cils_exam_controller.dart';
import '../features/cils_exam/views/cils_center_view.dart';
import '../features/cils_exam/views/cils_history_view.dart';
import '../features/cils_exam/views/cils_packages_view.dart';
import '../features/cils_exam/views/cils_prep_view.dart';
import '../features/cils_exam/views/cils_results_view.dart';
import '../features/cils_exam/views/cils_runner_view.dart';
import '../features/play_learn/controllers/play_learn_controller.dart';
import '../features/play_learn/views/play_learn_map_view.dart';
import '../features/play_learn/views/play_learn_milestone_view.dart';
import '../features/play_learn/views/play_learn_session_view.dart';
import '../features/play_learn/views/play_learn_summary_view.dart';

void _ensureShopDependencies() {
  if (!Get.isRegistered<ShopApiService>()) {
    Get.put<ShopApiService>(
      ShopApiService(apiClient: Get.find<ApiClient>()),
      permanent: true,
    );
  }

  if (!Get.isRegistered<ShopController>()) {
    Get.put<ShopController>(
      ShopController(apiService: Get.find<ShopApiService>()),
      permanent: true,
    );
  }
}

class AppPages {
  AppPages._();

  static const String initial = AppRoutes.bootstrap;

  static T _arguments<T>() => Get.arguments as T;

  static void _ensureRewardDependencies() {
    if (!Get.isRegistered<RewardApiService>()) {
      Get.lazyPut<RewardApiService>(
        () => RewardApiService(apiClient: Get.find<ApiClient>()),
        fenix: true,
      );
    }
    if (!Get.isRegistered<RewardController>()) {
      Get.lazyPut<RewardController>(
        () => RewardController(apiService: Get.find<RewardApiService>()),
        fenix: true,
      );
    }
  }

  static void _ensureCoursesApiService() {
    if (!Get.isRegistered<CoursesApiService>()) {
      Get.lazyPut<CoursesApiService>(
        () => CoursesApiService(apiClient: Get.find<ApiClient>()),
        fenix: true,
      );
    }
  }

  static void _ensureHomeDependencies() {
    if (!Get.isRegistered<HomeApiService>()) {
      Get.lazyPut<HomeApiService>(
        () => HomeApiService(apiClient: Get.find<ApiClient>()),
        fenix: true,
      );
    }

    if (!Get.isRegistered<HomeDashboardCacheService>()) {
      Get.lazyPut<HomeDashboardCacheService>(
        () => HomeDashboardCacheService(
          storageService: Get.find<StorageService>(),
        ),
        fenix: true,
      );
    }

    if (!Get.isRegistered<HomeController>()) {
      Get.lazyPut<HomeController>(
        () => HomeController(
          homeApiService: Get.find<HomeApiService>(),
          homeDashboardCacheService: Get.find<HomeDashboardCacheService>(),
          userSessionController: Get.find<UserSessionController>(),
        ),
        fenix: true,
      );
    }
  }

  static List<GetPage> pages = <GetPage>[
    GetPage(
      name: AppRoutes.login,
      page: () => const LoginView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<LoginController>(() => LoginController());
      }),
    ),

    GetPage(
      name: AppRoutes.accountSuspended,
      page: () {
        final dynamic rawArguments = Get.arguments;

        final AccountRestrictionDetails restriction =
            rawArguments is AccountRestrictionDetails
            ? rawArguments
            : AccountRestrictionDetails.fallback;

        return AccountSuspendedView(
          restriction: restriction,
          onContactSupportTap: () {
            Get.toNamed(AppRoutes.contactSupport);
          },
          onLogoutTap: () async {
            await Get.find<AuthService>()
                .clearLocalSessionAfterAccountDeletion();

            if (Get.isRegistered<UserSessionController>()) {
              Get.find<UserSessionController>().clear();
            }

            Get.offAllNamed(AppRoutes.login);
          },
        );
      },
    ),
    GetPage(
      name: AppRoutes.signup,
      page: () => const SignupView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SignupController>(() => SignupController());
      }),
    ),
    GetPage(
      name: AppRoutes.signupOtp,
      page: () => const OtpView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<SignupController>()) {
          Get.lazyPut<SignupController>(() => SignupController());
        }
      }),
    ),
    GetPage(
      name: AppRoutes.accountCreated,
      page: () => const AccountCreatedView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<SignupController>()) {
          Get.lazyPut<SignupController>(() => SignupController());
        }
      }),
    ),
    GetPage(
      name: AppRoutes.forgotPassword,
      page: () => const ForgotPasswordView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ForgotPasswordController>(() => ForgotPasswordController());
      }),
    ),
    GetPage(
      name: AppRoutes.forgotPasswordOtp,
      page: () => const ForgotPasswordOtpView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<ForgotPasswordController>()) {
          Get.lazyPut<ForgotPasswordController>(
            () => ForgotPasswordController(),
          );
        }
      }),
    ),
    GetPage(
      name: AppRoutes.resetPassword,
      page: () => const ResetPasswordView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<ForgotPasswordController>()) {
          Get.lazyPut<ForgotPasswordController>(
            () => ForgotPasswordController(),
          );
        }
      }),
    ),
    GetPage(
      name: AppRoutes.forgotPasswordSuccess,
      page: () => const PasswordChangedView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<ForgotPasswordController>()) {
          Get.lazyPut<ForgotPasswordController>(
            () => ForgotPasswordController(),
          );
        }
      }),
    ),
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SplashController>(() => SplashController());
      }),
    ),
    GetPage(
      name: AppRoutes.bootstrap,
      page: () => const AppBootstrapView(),
      binding: BindingsBuilder(() {
        Get.put<AppBootstrapController>(AppBootstrapController());
      }),
    ),
    GetPage(
      name: AppRoutes.home,
      page: () => const HomeView(),
      binding: BindingsBuilder(_ensureHomeDependencies),
    ),
    GetPage(
      name: AppRoutes.wrapper,
      page: () => const NavbarAndAppbarWrapper(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<LearningActivityApiService>()) {
          Get.lazyPut<LearningActivityApiService>(
            () => LearningActivityApiService(apiClient: Get.find<ApiClient>()),
            fenix: true,
          );
        }

        _ensureCoursesApiService();
        if (!Get.isRegistered<CoursesController>()) {
          Get.lazyPut<CoursesController>(
            () => CoursesController(
              coursesApiService: Get.find<CoursesApiService>(),
            ),
          );
        }
        if (!Get.isRegistered<MessagesMockService>()) {
          if (!Get.isRegistered<ChatSocketService>()) {
            Get.lazyPut<ChatSocketService>(
              () => ChatSocketService(tokenService: Get.find<TokenService>()),
            );
          }
          if (!Get.isRegistered<PresenceService>()) {
            Get.put<PresenceService>(PresenceService());
          }

          Get.lazyPut<MessagesMockService>(
            () => MessagesMockService(
              apiClient: Get.find<ApiClient>(),
              tokenService: Get.find<TokenService>(),
              chatSocketService: Get.find<ChatSocketService>(),
            ),
          );
        }
        if (!Get.isRegistered<MessagesController>()) {
          Get.lazyPut<MessagesController>(
            () => MessagesController(
              messagesMockService: Get.find<MessagesMockService>(),
            ),
          );
        }
        if (!Get.isRegistered<NotificationsApiService>()) {
          Get.lazyPut<NotificationsApiService>(
            () => NotificationsApiService(apiClient: Get.find<ApiClient>()),
            fenix: true,
          );
        }
        if (!Get.isRegistered<NavbarAndAppbarWrapperController>()) {
          Get.lazyPut<NavbarAndAppbarWrapperController>(
            () => NavbarAndAppbarWrapperController(),
            fenix: true,
          );
        }
      }),
    ),
    GetPage(
      name: AppRoutes.courseCatalog,
      page: () => const CourseCatalogView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CourseCatalogApiService>(
          () => CourseCatalogApiService(apiClient: Get.find<ApiClient>()),
        );
        Get.lazyPut<CourseCatalogController>(
          () => CourseCatalogController(
            courseCatalogApiService: Get.find<CourseCatalogApiService>(),
          ),
        );
      }),
    ),
    GetPage(
      name: AppRoutes.courseDetail,
      page: () {
        final CourseDetailRouteArguments args =
            _arguments<CourseDetailRouteArguments>();
        return CourseDetailView(controllerTag: args.controllerTag);
      },
      binding: BindingsBuilder(() {
        final CourseDetailRouteArguments args =
            _arguments<CourseDetailRouteArguments>();
        _ensureHomeDependencies();
        _ensureCoursesApiService();
        Get.lazyPut<CourseDetailController>(
          () => CourseDetailController(
            controllerTag: args.controllerTag,
            course: args.course,
            resumeChapter: args.resumeChapter,
            coursesApiService: Get.find<CoursesApiService>(),
            courseDeviceAccessService: Get.find<CourseDeviceAccessService>(),
          ),
          tag: args.controllerTag,
        );
      }),
    ),

    GetPage(
      name: AppRoutes.chapterDetail,
      page: () {
        final Object rawArgs = Get.arguments as Object;
        final String controllerTag = rawArgs is HomeChapterRouteArguments
            ? 'home-chapter-${rawArgs.lessonId}'
            : (rawArgs as ChapterDetailRouteArguments).controllerTag;
        return ChapterDetailView(controllerTag: controllerTag);
      },
      binding: BindingsBuilder(() {
        final Object rawArgs = Get.arguments as Object;
        final HomeChapterRouteArguments? homeArgs =
            rawArgs is HomeChapterRouteArguments ? rawArgs : null;
        final ChapterDetailRouteArguments? existingArgs =
            rawArgs is ChapterDetailRouteArguments ? rawArgs : null;
        final String controllerTag = homeArgs != null
            ? 'home-chapter-${homeArgs.lessonId}'
            : existingArgs!.controllerTag;
        final CourseChapterModel chapter = homeArgs == null
            ? existingArgs!.chapter
            : CourseChapterModel(
                id: homeArgs.lessonId,
                courseId: homeArgs.courseId,
                chapterId: homeArgs.chapterId,
                title: homeArgs.title,
                subtitle: homeArgs.subtitle,
                progress: homeArgs.progress,
                state: CourseChapterState.current,
                statusLabel: 'current_study'.tr,
              );
        Get.lazyPut<ChapterDetailApiService>(
          () => ChapterDetailApiService(apiClient: Get.find<ApiClient>()),
          tag: controllerTag,
        );
        Get.lazyPut<ChapterDetailController>(
          () => ChapterDetailController(
            chapter: chapter,
            chapterDetailApiService: Get.find<ChapterDetailApiService>(
              tag: controllerTag,
            ),
          ),
          tag: controllerTag,
        );
      }),
    ),

    GetPage(
      name: AppRoutes.vocabulary,
      page: () {
        final ControllerTagRouteArguments args =
            _arguments<ControllerTagRouteArguments>();

        return VocabularyView(controllerTag: args.controllerTag);
      },
      binding: BindingsBuilder(() {
        final Object routeArgs = Get.arguments as Object;

        final VocabularyRouteArguments args =
            routeArgs is VocabularyRouteArguments
            ? routeArgs
            : VocabularyRouteArguments(
                controllerTag:
                    (routeArgs as ControllerTagRouteArguments).controllerTag,
              );

        Get.lazyPut<VocabularyApiService>(
          () => VocabularyApiService(apiClient: Get.find<ApiClient>()),
          tag: args.controllerTag,
        );

        Get.put<VocabularyController>(
          VocabularyController(
            lessonId: args.lessonId,
            vocabularyApiService: Get.find<VocabularyApiService>(
              tag: args.controllerTag,
            ),
            userSessionController: Get.find<UserSessionController>(),
            ttsService: Get.find<ItalianTtsService>(),
          ),
          tag: args.controllerTag,
        );
      }),
    ),

    GetPage(
      name: AppRoutes.quiz,
      page: () {
        final Object args = Get.arguments as Object;
        final String controllerTag = args is QuizRouteArguments
            ? args.controllerTag
            : (args as ControllerTagRouteArguments).controllerTag;
        return QuizView(
          controllerTag: controllerTag,
          controller: Get.find<QuizController>(tag: controllerTag),
        );
      },
      binding: BindingsBuilder(() {
        final Object routeArgs = Get.arguments as Object;
        final QuizRouteArguments args = routeArgs is QuizRouteArguments
            ? routeArgs
            : QuizRouteArguments(
                controllerTag:
                    (routeArgs as ControllerTagRouteArguments).controllerTag,
              );
        Get.lazyPut<QuizMockService>(
          () => QuizMockService(),
          tag: args.controllerTag,
        );
        Get.lazyPut<QuizApiService>(
          () => QuizApiService(apiClient: Get.find<ApiClient>()),
          tag: args.controllerTag,
        );
        Get.put<QuizController>(
          QuizController(
            quizMockService: Get.find<QuizMockService>(tag: args.controllerTag),
            quizApiService: Get.find<QuizApiService>(tag: args.controllerTag),
            lessonId: args.lessonId,
            courseId: args.courseId,
            chapterTitle: args.chapterTitle,
            startOver: args.startOver,
            isExamMode: args.isExamMode,
            questionCount: args.questionCount,
            initialQuestions: args.initialQuestions,
            externalAnswerHandler: args.externalAnswerHandler,
          ),
          tag: args.controllerTag,
        );
      }),
    ),

    GetPage(
      name: AppRoutes.quizCompletion,
      page: () {
        final QuizControllerRouteArguments args =
            _arguments<QuizControllerRouteArguments>();
        return QuizCompletionView(
          controllerTag: args.controllerTag,
          controller: args.controller,
        );
      },
    ),
    GetPage(
      name: AppRoutes.quizReviewAnswers,
      page: () {
        final QuizControllerRouteArguments args =
            _arguments<QuizControllerRouteArguments>();
        return QuizReviewAnswersView(
          controllerTag: args.controllerTag,
          controller: args.controller,
        );
      },
    ),
    GetPage(
      name: AppRoutes.proOrderSummary,
      page: () {
        final ProOrderSummaryRouteArguments args =
            _arguments<ProOrderSummaryRouteArguments>();

        return ProOrderSummaryView(controllerTag: args.controllerTag);
      },
      binding: BindingsBuilder(() {
        final ProOrderSummaryRouteArguments args =
            _arguments<ProOrderSummaryRouteArguments>();

        Get.lazyPut<ProCheckoutController>(
          () => ProCheckoutController(
            proCheckoutApiService: Get.find<ProCheckoutApiService>(),
            billingService: Get.find<CourseGooglePlayBillingService>(),
            recoveryService: Get.find<CoursePurchaseRecoveryService>(),
            courseId: args.courseId,
            courseName: args.courseName,
            lessonCount: args.lessonCount,
            onPurchaseCompleted: Get.find<CourseDetailController>(
              tag: args.courseDetailControllerTag,
            ).refreshAfterPurchase,
          ),
          tag: args.controllerTag,
        );
      }),
    ),

    GetPage(
      name: AppRoutes.proCheckout,
      page: () {
        final ControllerTagRouteArguments args =
            _arguments<ControllerTagRouteArguments>();
        return ProCheckoutView(controllerTag: args.controllerTag);
      },
    ),
    GetPage(
      name: AppRoutes.proPurchaseSuccess,
      page: () {
        final ControllerTagRouteArguments args =
            _arguments<ControllerTagRouteArguments>();
        return ProPurchaseSuccessView(controllerTag: args.controllerTag);
      },
    ),

    GetPage(
      name: AppRoutes.courseCertificate,
      page: () {
        final CourseCertificateRouteArguments args =
            _arguments<CourseCertificateRouteArguments>();

        return CourseCertificateView(controllerTag: args.controllerTag);
      },
      binding: BindingsBuilder(() {
        final CourseCertificateRouteArguments args =
            _arguments<CourseCertificateRouteArguments>();

        Get.lazyPut<CourseCertificateApiService>(
          () => CourseCertificateApiService(apiClient: Get.find<ApiClient>()),
          tag: args.controllerTag,
        );

        Get.lazyPut<CourseCertificateController>(
          () => CourseCertificateController(
            attemptId: args.attemptId,
            certificateApiService: Get.find<CourseCertificateApiService>(
              tag: args.controllerTag,
            ),
          ),
          tag: args.controllerTag,
        );
      }),
    ),

    GetPage(
      name: AppRoutes.finalExamOverview,
      page: () {
        final FinalExamRouteArguments args =
            _arguments<FinalExamRouteArguments>();
        return FinalExamOverviewView(controllerTag: args.controllerTag);
      },
      binding: BindingsBuilder(() {
        final FinalExamRouteArguments args =
            _arguments<FinalExamRouteArguments>();
        Get.lazyPut<FinalExamApiService>(
          () => FinalExamApiService(apiClient: Get.find<ApiClient>()),
          tag: args.controllerTag,
        );
        Get.lazyPut<FinalExamController>(
          () => FinalExamController(
            controllerTag: args.controllerTag,
            courseId: args.courseId,
            finalExamApiService: Get.find<FinalExamApiService>(
              tag: args.controllerTag,
            ),
          ),
          tag: args.controllerTag,
        );
      }),
    ),
    GetPage(
      name: AppRoutes.finalExamListening,
      page: () {
        final ControllerTagRouteArguments args =
            _arguments<ControllerTagRouteArguments>();
        return FinalExamListeningView(controllerTag: args.controllerTag);
      },
    ),
    GetPage(
      name: AppRoutes.finalExamWriting,
      page: () {
        final ControllerTagRouteArguments args =
            _arguments<ControllerTagRouteArguments>();
        return FinalExamWritingView(controllerTag: args.controllerTag);
      },
    ),
    GetPage(
      name: AppRoutes.finalExamSpeaking,
      page: () {
        final ControllerTagRouteArguments args =
            _arguments<ControllerTagRouteArguments>();
        return FinalExamSpeakingView(controllerTag: args.controllerTag);
      },
    ),
    GetPage(
      name: AppRoutes.finalExamSuccess,
      page: () {
        final ControllerTagRouteArguments args =
            _arguments<ControllerTagRouteArguments>();
        return FinalExamSuccessView(controllerTag: args.controllerTag);
      },
    ),
    GetPage(
      name: AppRoutes.finalExamResult,
      page: () {
        final Object rawArguments = Get.arguments as Object;

        final String controllerTag =
            rawArguments is FinalExamResultRouteArguments
            ? rawArguments.controllerTag
            : (rawArguments as ControllerTagRouteArguments).controllerTag;

        return FinalExamResultView(controllerTag: controllerTag);
      },
      binding: BindingsBuilder(() {
        final Object rawArguments = Get.arguments as Object;

        // Existing submission flow already has its controller.
        if (rawArguments is! FinalExamResultRouteArguments) {
          return;
        }

        final FinalExamResultRouteArguments args = rawArguments;

        if (!Get.isRegistered<FinalExamApiService>(tag: args.controllerTag)) {
          Get.lazyPut<FinalExamApiService>(
            () => FinalExamApiService(apiClient: Get.find<ApiClient>()),
            tag: args.controllerTag,
          );
        }

        if (!Get.isRegistered<FinalExamController>(tag: args.controllerTag)) {
          Get.lazyPut<FinalExamController>(
            () => FinalExamController(
              controllerTag: args.controllerTag,
              courseId: args.courseId,
              initialAttemptId: args.attemptId,
              loadOverviewOnInit: false,
              finalExamApiService: Get.find<FinalExamApiService>(
                tag: args.controllerTag,
              ),
            ),
            tag: args.controllerTag,
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.webinar,
      page: () => const WebinarView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<WebinarApiService>()) {
          Get.lazyPut<WebinarApiService>(
            () => WebinarApiService(apiClient: Get.find<ApiClient>()),
          );
        }
        if (!Get.isRegistered<WebinarAgoraService>()) {
          Get.lazyPut<WebinarAgoraService>(() => WebinarAgoraService());
        }
        if (!Get.isRegistered<WebinarSocketService>()) {
          Get.lazyPut<WebinarSocketService>(() => WebinarSocketService());
        }
        if (!Get.isRegistered<WebinarController>()) {
          Get.lazyPut<WebinarController>(
            () => WebinarController(
              webinarApiService: Get.find<WebinarApiService>(),
              webinarAgoraService: Get.find<WebinarAgoraService>(),
              webinarSocketService: Get.find<WebinarSocketService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.shop,
      page: () => const ShopView(),
      binding: BindingsBuilder(_ensureShopDependencies),
    ),
    GetPage(
      name: AppRoutes.aiRefillCenter,
      page: () => const AiRefillCenterPage(),
    ),
    GetPage(
      name: AppRoutes.adFreeStore,
      page: () => const AdFreeStoreView(),
      binding: BindingsBuilder(_ensureShopDependencies),
    ),
    GetPage(name: AppRoutes.orderSummary, page: () => const OrderSummaryPage()),
    GetPage(name: AppRoutes.checkout, page: () => const CheckoutPage()),
    GetPage(
      name: AppRoutes.purchaseCompleted,
      page: () => const PurchaseCompletedPage(),
    ),
    GetPage(name: AppRoutes.streakFreeze, page: () => const StreakFreezeView()),
    GetPage(
      name: AppRoutes.streakFreezeOrderSummary,
      page: () => const StreakOrderSummaryView(),
    ),

    GetPage(
      name: AppRoutes.cvCreditStore,
      page: () => const CvCreditStoreView(),
      binding: BindingsBuilder(_ensureShopDependencies),
    ),

    GetPage(
      name: AppRoutes.cvCreditOrderSummary,
      page: () => const CvCreditOrderSummaryView(),
      binding: BindingsBuilder(_ensureShopDependencies),
    ),
    GetPage(
      name: AppRoutes.orderHistory,
      page: () => const OrderHistoryView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<ShopApiService>()) {
          Get.lazyPut<ShopApiService>(
            () => ShopApiService(apiClient: Get.find<ApiClient>()),
            fenix: true,
          );
        }
        Get.lazyPut<ShopOrderHistoryController>(
          () => ShopOrderHistoryController(
            apiService: Get.find<ShopApiService>(),
          ),
        );
      }),
    ),

    GetPage(
      name: AppRoutes.guide,
      page: () => const GuideView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<GuideController>(() => GuideController());
      }),
    ),

    GetPage(
      name: AppRoutes.guideFaq,
      page: () => const GuideFaqView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<GuideController>()) {
          Get.lazyPut<GuideController>(() => GuideController());
        }
      }),
    ),

    GetPage(
      name: AppRoutes.rewards,
      page: () => const RewardsView(),
      binding: BindingsBuilder(_ensureRewardDependencies),
    ),

    GetPage(
      name: AppRoutes.rewardChest,
      page: () => const RewardChestView(),
      binding: BindingsBuilder(_ensureRewardDependencies),
    ),

    GetPage(
      name: AppRoutes.rewardsHistory,
      page: () => const RewardsHistoryView(),
      binding: BindingsBuilder(_ensureRewardDependencies),
    ),

    GetPage(
      name: AppRoutes.rewardDetails,
      page: () => const RewardDetailsView(),
      binding: BindingsBuilder(_ensureRewardDependencies),
    ),

    GetPage(
      name: AppRoutes.contactSupport,
      page: () => const ContactSupportView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<ContactController>(() => ContactController(), fenix: true);
      }),
    ),

    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<SettingsController>(
          () => SettingsController(
            userSettingsService: Get.find<UserSettingsService>(),
            authService: Get.find<AuthService>(),
          ),
          fenix: true,
        );
      }),
    ),
    GetPage(
      name: AppRoutes.privacyPolicy,
      page: () => const PrivacyPolicyView(),
    ),
    GetPage(
      name: AppRoutes.termsOfService,
      page: () => const TermsOfServiceView(),
    ),
    GetPage(
      name: AppRoutes.profileSecurity,
      page: () => const ProfileSecurityView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<SettingsController>()) {
          Get.lazyPut<SettingsController>(
            () => SettingsController(
              userSettingsService: Get.find<UserSettingsService>(),
              authService: Get.find<AuthService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),
    GetPage(
      name: AppRoutes.webinarLive,
      page: () => const WebinarLiveView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<WebinarApiService>()) {
          Get.lazyPut<WebinarApiService>(
            () => WebinarApiService(apiClient: Get.find<ApiClient>()),
          );
        }
        if (!Get.isRegistered<WebinarAgoraService>()) {
          Get.lazyPut<WebinarAgoraService>(() => WebinarAgoraService());
        }
        if (!Get.isRegistered<WebinarSocketService>()) {
          Get.lazyPut<WebinarSocketService>(() => WebinarSocketService());
        }
        if (!Get.isRegistered<WebinarController>()) {
          Get.lazyPut<WebinarController>(
            () => WebinarController(
              webinarApiService: Get.find<WebinarApiService>(),
              webinarAgoraService: Get.find<WebinarAgoraService>(),
              webinarSocketService: Get.find<WebinarSocketService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.changePassword,
      page: () => const ChangePasswordView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<SettingsController>()) {
          Get.lazyPut<SettingsController>(
            () => SettingsController(
              userSettingsService: Get.find<UserSettingsService>(),
              authService: Get.find<AuthService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.profilePhoto,
      page: () => const ProfilePhotoView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<SettingsController>()) {
          Get.lazyPut<SettingsController>(
            () => SettingsController(
              userSettingsService: Get.find<UserSettingsService>(),
              authService: Get.find<AuthService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.verifyContact,
      page: () => const VerifyContactView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<SettingsController>()) {
          Get.lazyPut<SettingsController>(
            () => SettingsController(
              userSettingsService: Get.find<UserSettingsService>(),
              authService: Get.find<AuthService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.profileSuccess,
      page: () => const SettingsSuccessView(),
    ),

    GetPage(
      name: AppRoutes.deleteAccountConfirm,
      page: () => const DeleteAccountConfirmView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<SettingsController>()) {
          Get.lazyPut<SettingsController>(
            () => SettingsController(
              userSettingsService: Get.find<UserSettingsService>(),
              authService: Get.find<AuthService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.verbDetails,
      page: () => const VerbDetailsView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PracticeHubController>()) {
          Get.lazyPut<PracticeHubController>(
            () => PracticeHubController(
              coursesApiService: Get.find<CoursesApiService>(),
              practiceHubApiService: Get.find<PracticeHubApiService>(),
            ),
            fenix: true,
          );
        }

        final Object? args = Get.arguments;

        if (args is Map<String, dynamic>) {
          Get.find<PracticeHubController>().setSelectedVerbForDetails(args);
        } else if (args is Map) {
          Get.find<PracticeHubController>().setSelectedVerbForDetails(
            Map<String, dynamic>.from(args),
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.survivalItalian,
      page: () => const SurvivalItalianView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PracticeHubController>()) {
          Get.lazyPut<PracticeHubController>(
            () => PracticeHubController(
              coursesApiService: Get.find<CoursesApiService>(),
              practiceHubApiService: Get.find<PracticeHubApiService>(),
            ),
            fenix: true,
          );
        }
        Get.find<PracticeHubController>().loadSurvivalItalian(showError: false);
      }),
    ),

    GetPage(
      name: AppRoutes.jobSentences,
      page: () => const JobSentencesView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PracticeHubController>()) {
          Get.lazyPut<PracticeHubController>(
            () => PracticeHubController(
              coursesApiService: Get.find<CoursesApiService>(),
              practiceHubApiService: Get.find<PracticeHubApiService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.jobDetails,
      page: () => const JobDetailsView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PracticeHubController>()) {
          Get.lazyPut<PracticeHubController>(
            () => PracticeHubController(
              coursesApiService: Get.find<CoursesApiService>(),
              practiceHubApiService: Get.find<PracticeHubApiService>(),
            ),
            fenix: true,
          );
        }
        if (!Get.isRegistered<JobSentencesController>()) {
          Get.lazyPut<JobSentencesController>(
            () => JobSentencesController(
              apiService: Get.find<JobSentencesApiService>(),
              ttsService: Get.find<ItalianTtsService>(),
            ),
            fenix: true,
          );
        }
        final Object? rawArgs = Get.arguments;
        if (rawArgs is HomeJobTrackRouteArguments) {
          Get.find<JobSentencesController>().prepareCareerTrack(
            JobCareerTrackModel(
              id: rawArgs.id,
              title: rawArgs.title,
              subtitleBn: rawArgs.subtitle,
              description: '',
              iconKey: rawArgs.iconKey,
              cardColor: rawArgs.cardColor,
              sortOrder: 0,
              moduleCount: rawArgs.moduleCount,
              sentenceCount: rawArgs.sentenceCount,
              learnedSentenceCount: rawArgs.learnedSentenceCount,
            ),
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.jobPhraseDetails,
      page: () => const JobPhraseDetailsView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PracticeHubController>()) {
          Get.lazyPut<PracticeHubController>(
            () => PracticeHubController(
              coursesApiService: Get.find<CoursesApiService>(),
              practiceHubApiService: Get.find<PracticeHubApiService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),

    GetPage(
      name: AppRoutes.playLearn,
      page: () => const PlayLearnMapView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<PlayLearnController>(PlayLearnController.new, fenix: true);
      }),
    ),
    GetPage(
      name: AppRoutes.playLearnMilestone,
      page: () => const PlayLearnMilestoneView(),
    ),
    GetPage(
      name: AppRoutes.playLearnSession,
      page: () => const PlayLearnSessionView(),
    ),
    GetPage(
      name: AppRoutes.playLearnSummary,
      page: () => const PlayLearnSummaryView(),
    ),

    GetPage(
      name: AppRoutes.cefrTest,
      page: () => const CefrHomeView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CefrTestController>(CefrTestController.new, fenix: true);
      }),
    ),
    GetPage(name: AppRoutes.cefrPackages, page: () => const CefrPackagesView()),
    GetPage(name: AppRoutes.cefrCheckout, page: () => const CefrCheckoutView()),
    GetPage(
      name: AppRoutes.cefrTestStart,
      page: () => const CefrTestIntroView(),
    ),
    GetPage(name: AppRoutes.cefrSpeaking, page: () => const CefrSpeakingView()),
    GetPage(
      name: AppRoutes.cefrQuestions,
      page: () => const CefrQuestionView(),
    ),
    GetPage(name: AppRoutes.cefrResults, page: () => const CefrResultsView()),
    GetPage(
      name: AppRoutes.cefrResultsDetail,
      page: () => const CefrDetailedResultsView(),
    ),
    GetPage(
      name: AppRoutes.cilsExam,
      page: () => const CilsPrepView(),
      binding: BindingsBuilder(() {
        Get.lazyPut<CilsExamController>(CilsExamController.new, fenix: true);
      }),
    ),
    GetPage(name: AppRoutes.cilsHistory, page: () => const CilsHistoryView()),
    GetPage(name: AppRoutes.cilsPackages, page: () => const CilsPackagesView()),
    GetPage(name: AppRoutes.cilsCheckout, page: () => const CilsCheckoutView()),
    GetPage(name: AppRoutes.cilsCenter, page: () => const CilsCenterView()),
    GetPage(name: AppRoutes.cilsRunner, page: () => const CilsRunnerView()),
    GetPage(name: AppRoutes.cilsResults, page: () => const CilsResultsView()),

    GetPage(
      name: AppRoutes.dailyChallenges,
      page: () => const DailyChallengesView(),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<PracticeHubController>()) {
          Get.lazyPut<PracticeHubController>(
            () => PracticeHubController(
              coursesApiService: Get.find<CoursesApiService>(),
              practiceHubApiService: Get.find<PracticeHubApiService>(),
            ),
            fenix: true,
          );
        }
        Get.find<PracticeHubController>().loadDailyChallenges(showError: false);
      }),
    ),

    GetPage(
      name: AppRoutes.messages,
      page: () => MessagesView(onBackTap: () => Get.back<void>()),
      binding: BindingsBuilder(() {
        if (!Get.isRegistered<ChatSocketService>()) {
          Get.lazyPut<ChatSocketService>(
            () => ChatSocketService(tokenService: Get.find<TokenService>()),
            fenix: true,
          );
        }

        if (!Get.isRegistered<PresenceService>()) {
          Get.put<PresenceService>(PresenceService(), permanent: true);
        }

        if (!Get.isRegistered<MessagesMockService>()) {
          Get.lazyPut<MessagesMockService>(
            () => MessagesMockService(
              apiClient: Get.find<ApiClient>(),
              tokenService: Get.find<TokenService>(),
              chatSocketService: Get.find<ChatSocketService>(),
            ),
            fenix: true,
          );
        }

        if (!Get.isRegistered<MessagesController>()) {
          Get.lazyPut<MessagesController>(
            () => MessagesController(
              messagesMockService: Get.find<MessagesMockService>(),
            ),
            fenix: true,
          );
        }
      }),
    ),
  ];
}
