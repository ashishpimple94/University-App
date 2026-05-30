import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../features/auth/auth_controller.dart';
import '../features/profile/profile_controller.dart';
import '../ui/screens/admin/admin_demo_screen.dart';
import '../ui/screens/analytics/analytics_dashboard_screen.dart';
import '../ui/screens/auth/forgot_password_screen.dart';
import '../ui/screens/auth/login_screen.dart';
import '../ui/screens/auth/register_screen.dart';
import '../ui/screens/interview/interview_hub_screen.dart';
import '../ui/screens/pdf/pdf_library_screen.dart';
import '../ui/screens/subscription/subscription_screen.dart';
import '../ui/screens/subscription/plan_selection_screen.dart';
import '../features/subscription/subscription_controller.dart';
import '../ui/screens/document/document_hub_screen.dart';
import '../ui/screens/document/modules/books/books_screen.dart';
import '../ui/screens/document/modules/imp_shlokas/imp_shlokas_screen.dart';
import '../ui/screens/document/modules/mcq/mcq_module_screen.dart';
import '../ui/screens/document/modules/notes/notes_module_screen.dart';
import '../ui/screens/document/modules/notes/notes_subjects_screen.dart';
import '../ui/screens/document/modules/notes/notes_papers_screen.dart';
import '../ui/screens/document/modules/notes/notes_chapters_screen.dart';
import '../ui/screens/document/modules/notes/chapter_detail_screen.dart';
import '../ui/screens/document/modules/previous_year/pyq_module_screen.dart';
import '../ui/screens/document/modules/syllabus/syllabus_screen.dart';
import '../ui/screens/document/modules/test/test_module_screen.dart';
import '../ui/screens/home/home_screen.dart';
import '../ui/screens/paywall/paywall_screen.dart';
import '../ui/screens/profile/profile_form_screen.dart';
import '../ui/screens/exam/backend_exam_screen.dart';
import '../ui/screens/exam/exam_list_screen.dart';
import '../ui/screens/quiz/quiz_screen.dart';
import '../ui/screens/video/video_screen.dart';
import '../features/document/doc_models.dart';
import '../ui/screens/splash/splash_screen.dart';

final appRouterProvider = Provider<GoRouter>((ref) {
  final notifier = RouterNotifier(ref);
  ref.onDispose(notifier.dispose);

  return GoRouter(
    initialLocation: '/splash',
    refreshListenable: notifier,
    redirect: notifier.redirect,
    routes: [
      GoRoute(
        path: '/splash',
        builder: (context, state) => const SplashScreen(),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const LoginScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) => const RegisterScreen(),
      ),
      GoRoute(
        path: '/forgot-password',
        builder: (context, state) => const ForgotPasswordScreen(),
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileFormScreen(),
      ),
      GoRoute(
        path: '/choose-plan',
        builder: (context, state) => const PlanSelectionScreen(),
      ),
      GoRoute(
        path: '/home',
        builder: (context, state) => const HomeScreen(),
        routes: [
          GoRoute(
            path: 'profile',
            builder: (context, state) => const ProfileFormScreen(),
          ),
          GoRoute(
            path: 'document',
            builder: (context, state) => const DocumentHubScreen(),
            routes: [
              GoRoute(
                path: 'notes',
                builder: (context, state) => const NotesModuleScreen(),
                routes: [
                  GoRoute(
                    path: ':lang',
                    builder: (context, state) {
                      final lang = _parseLang(state.pathParameters['lang']);
                      return NotesSubjectsScreen(lang: lang);
                    },
                    routes: [
                      GoRoute(
                        path: ':subjectId',
                        builder: (context, state) {
                          final lang = _parseLang(state.pathParameters['lang']);
                          final subjectId = state.pathParameters['subjectId']!;
                          return NotesPapersScreen(lang: lang, subjectId: subjectId);
                        },
                        routes: [
                          GoRoute(
                            path: ':paperId',
                            builder: (context, state) {
                              final lang =
                                  _parseLang(state.pathParameters['lang']);
                              final subjectId =
                                  state.pathParameters['subjectId']!;
                              final paperId = state.pathParameters['paperId']!;
                              return NotesChaptersScreen(
                                lang: lang,
                                subjectId: subjectId,
                                paperId: paperId,
                              );
                            },
                            routes: [
                              GoRoute(
                                path: ':chapterId',
                                builder: (context, state) {
                                  final lang =
                                      _parseLang(state.pathParameters['lang']);
                                  final subjectId =
                                      state.pathParameters['subjectId']!;
                                  final paperId =
                                      state.pathParameters['paperId']!;
                                  final chapterId =
                                      state.pathParameters['chapterId']!;
                                  return ChapterDetailScreen(
                                    lang: lang,
                                    subjectId: subjectId,
                                    paperId: paperId,
                                    chapterId: chapterId,
                                  );
                                },
                              ),
                            ],
                          ),
                        ],
                      ),
                    ],
                  ),
                ],
              ),
              GoRoute(
                path: 'mcq',
                builder: (context, state) => const McqModuleScreen(),
              ),
              GoRoute(
                path: 'pyq',
                builder: (context, state) => const PyqModuleScreen(),
              ),
              GoRoute(
                path: 'test',
                builder: (context, state) => const TestModuleScreen(),
                routes: [
                  GoRoute(
                    path: ':quizId',
                    builder: (context, state) {
                      final quizId = state.pathParameters['quizId']!;
                      final timerRaw = state.uri.queryParameters['timer'];
                      final timerSec = int.tryParse(timerRaw ?? '');
                      final timerSeconds =
                          timerSec != null && timerSec > 0 ? timerSec : null;
                      return QuizScreen(
                        quizId: quizId,
                        timerSeconds: timerSeconds,
                      );
                    },
                  ),
                ],
              ),
              GoRoute(
                path: 'syllabus',
                builder: (context, state) => const SyllabusScreen(),
              ),
              GoRoute(
                path: 'shlokas',
                builder: (context, state) => const ImpShlokasScreen(),
              ),
              GoRoute(
                path: 'books',
                builder: (context, state) => const BooksScreen(),
              ),
            ],
          ),
          GoRoute(
            path: 'video',
            builder: (context, state) => const VideoScreen(),
          ),
          GoRoute(
            path: 'paywall',
            builder: (context, state) => const PaywallScreen(),
          ),
          GoRoute(
            path: 'pdf-library',
            builder: (context, state) => const PdfLibraryScreen(),
          ),
          GoRoute(
            path: 'interview',
            builder: (context, state) => const InterviewHubScreen(),
          ),
          GoRoute(
            path: 'subscription',
            builder: (context, state) => const SubscriptionScreen(),
          ),
          GoRoute(
            path: 'analytics',
            builder: (context, state) => const AnalyticsDashboardScreen(),
          ),
          GoRoute(
            path: 'admin',
            builder: (context, state) => const AdminDemoScreen(),
          ),
          // Live exams list
          GoRoute(
            path: 'exams',
            builder: (context, state) => const ExamListScreen(),
          ),
          // Backend-connected exam screen (timer from server)
          GoRoute(
            path: 'exam/:examId',
            builder: (context, state) {
              final examId = state.pathParameters['examId']!;
              return BackendExamScreen(examId: examId);
            },
          ),
        ],
      ),
    ],
  );
});

class RouterNotifier extends ChangeNotifier {
  RouterNotifier(this._ref) {
    _ref.listen(authControllerProvider, (prev, next) => notifyListeners());
    _ref.listen(profileControllerProvider, (prev, next) => notifyListeners());
    _ref.listen(subscriptionControllerProvider, (prev, next) => notifyListeners());
  }

  final Ref _ref;

  String? redirect(BuildContext context, GoRouterState state) {
    final auth = _ref.read(authControllerProvider);
    final profile = _ref.read(profileControllerProvider);
    final subscription = _ref.read(subscriptionControllerProvider);

    final isLoading =
        auth.isLoading || profile.isLoading || subscription.isLoading;
    if (isLoading) return null;

    final isSignedIn = auth.valueOrNull?.isSignedIn ?? false;
    final isProfileComplete = profile.valueOrNull?.isComplete ?? false;
    final hasChosenPlan = subscription.valueOrNull?.hasChosenPlan ?? false;

    final location = state.matchedLocation;
    final onSplash = location == '/splash';
    final onLogin = location == '/login';
    final onRegister = location == '/register';
    final onForgot = location == '/forgot-password';
    final onProfile = location == '/profile';
    final onChoosePlan = location == '/choose-plan';

    if (onSplash) return null;

    if (!isSignedIn) {
      if (onLogin || onRegister || onForgot) return null;
      return '/login';
    }

    if (!isProfileComplete) {
      if (onProfile) return null;
      return '/profile';
    }

    // Onboarding route only — send completed users to in-app profile editor
    if (onProfile) return '/home/profile';

    // Profile done — must pick a plan once (optional skip → Basic free)
    if (!hasChosenPlan) {
      if (onChoosePlan) return null;
      return '/choose-plan';
    }

    // Block auth / plan setup screens only (profile is allowed under /home/profile)
    if (onLogin || onRegister || onForgot || onChoosePlan) {
      return '/home';
    }

    return null;
  }
}

DocLanguage _parseLang(String? key) {
  switch (key) {
    case 'en':
      return DocLanguage.english;
    case 'hi':
      return DocLanguage.hindi;
    case 'mr':
      return DocLanguage.marathi;
  }
  return DocLanguage.english;
}

