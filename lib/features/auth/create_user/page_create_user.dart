import 'package:cluemap/features/auth/auth_provider.dart';
import 'package:cluemap/features/auth/create_user/validation/create_user_onboarding_validation.dart';
import 'package:cluemap/features/auth/create_user/widgets/create_user_complete_celebration.dart';
import 'package:cluemap/features/auth/create_user/widgets/create_user_step_footer.dart';
import 'package:cluemap/features/auth/create_user/widgets/create_user_step1_name.dart';
import 'package:cluemap/features/auth/create_user/widgets/create_user_step2_birthdate.dart';
import 'package:cluemap/features/auth/create_user/widgets/wisget_create_user_step_indicator.dart';
import 'package:cluemap/shared/page_router.dart';
import 'package:cluemap/shared/l10n/app_localizations.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_symbols_icons/symbols.dart';

class PageCreateUser extends ConsumerStatefulWidget {
  const PageCreateUser({super.key});

  @override
  ConsumerState<PageCreateUser> createState() => _PageCreateUserState();
}

class _PageCreateUserState extends ConsumerState<PageCreateUser> {
  static const int _stepCount = 2;

  late final PageController _pageController;
  int _stepIndex = 0;

  String _name = '';
  DateTime? _birthdate;
  bool _submitting = false;
  int _nameErrorReveal = 0;
  final int _birthdateErrorReveal = 0;

  /// While true, step content must not run entrance animation (page is sliding).
  bool _pageTransitioning = false;

  /// Last programmatic navigation was forward (Next), not back — drives entrance animation.
  bool _lastNavWasForward = false;

  @override
  void initState() {
    super.initState();
    _pageController = PageController();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  Future<void> _goToStep(int index) async {
    if (!mounted) return;
    final prev = _stepIndex;
    if (prev == 0 && index == 1) {
      FocusManager.instance.primaryFocus?.unfocus();
    }
    final forward = index > prev;
    setState(() {
      _pageTransitioning = true;
      _stepIndex = index;
      _lastNavWasForward = forward;
    });
    await _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeOutCubic,
    );
    if (!mounted) return;
    setState(() => _pageTransitioning = false);
  }

  Future<void> _goNext() async {
    if (_stepIndex >= _stepCount - 1) return;
    await _goToStep(_stepIndex + 1);
  }

  Future<void> _goBack() async {
    if (_stepIndex <= 0) return;
    await _goToStep(_stepIndex - 1);
  }

  Future<void> _onNextFromBar() async {
    final l10n = AppLocalizations.of(context)!;
    if (_stepIndex != 0) return;
    if (CreateUserOnboardingValidation.name(l10n, _name) != null) {
      setState(() => _nameErrorReveal++);
      return;
    }
    await _goNext();
  }

  Future<void> _onLeadingBack() async {
    if (_submitting) return;
    if (_stepIndex > 0) {
      await _goBack();
      return;
    }
    if (!context.mounted) return;
    context.go(AppRoutes.home);
  }

  Future<void> _onComplete() async {
    final l10n = AppLocalizations.of(context)!;
    final nameErr = CreateUserOnboardingValidation.name(l10n, _name);
    final bdErr = CreateUserOnboardingValidation.birthdate(l10n, _birthdate);
    if (nameErr != null || bdErr != null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(nameErr ?? bdErr!)),
      );
      return;
    }

    setState(() => _submitting = true);
    try {
      await finalizeOnboardingAfterCreateUser(
        displayName: _name,
        birthdate: _birthdate!,
      );
      if (!mounted) return;

      // Show celebration before [refreshProfileAfterFinalize]: refreshing first
      // updates [profileProvider], then GoRouter redirects off `/create-user`
      // immediately and this route (and dialog) never stay visible.
      final theme = Theme.of(context);
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return Dialog(
            backgroundColor: theme.colorScheme.surface,
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 24),
              child: CreateUserCompleteCelebration(
                message: l10n.auth_createUser_complete,
                onFinished: () => Navigator.of(dialogContext).pop(),
              ),
            ),
          );
        },
      );

      if (!mounted) return;

      await refreshProfileAfterFinalize(ref);
      if (!mounted) return;

      if (mounted) context.go(AppRoutes.home);
    } on ProfileRefreshAfterFinalizeException {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.auth_createUser_profileRefreshError)),
        );
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(l10n.auth_createUser_finalizeError)),
        );
      }
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    final birthdateValid = _birthdate != null &&
        CreateUserOnboardingValidation.birthdate(l10n, _birthdate) == null;
    final birthdateAgeYears = birthdateValid
        ? CreateUserOnboardingValidation.completedAgeYears(_birthdate!)
        : null;

    final canPopOnboardingStep = _stepIndex > 0;
    final backButtonEnabled = canPopOnboardingStep && !_submitting;

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) async {
        if (didPop) return;
        if (_stepIndex > 0) {
          await _goBack();
          return;
        }
        if (context.mounted) {
          context.go(AppRoutes.home);
        }
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: false,
          titleSpacing: 0,
          title: Row(
            children: [
              IconButton(
                icon: Icon(
                  Symbols.arrow_back_ios_new_rounded,
                  weight: 400,
                  opticalSize: 24,
                  color: backButtonEnabled
                      ? colorScheme.onSurface
                      : colorScheme.onSurface.withValues(alpha: 0.38),
                ),
                onPressed: backButtonEnabled ? _onLeadingBack : null,
              ),
              Expanded(
                child: CreateUserStepIndicator(
                  stepIndex: _stepIndex,
                  stepCount: _stepCount,
                  padding: const EdgeInsets.fromLTRB(0, 0, 16, 0),
                ),
              ),
            ],
          ),
        ),
        body: SafeArea(
          child: PageView(
            controller: _pageController,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              CreateUserStep1Name(
                isActive: _stepIndex == 0 && !_pageTransitioning,
                animateEntrance: _stepIndex == 0 &&
                    !_pageTransitioning &&
                    _lastNavWasForward,
                name: _name,
                maxLength: CreateUserOnboardingValidation.nameMaxLength,
                validate: (value) =>
                    CreateUserOnboardingValidation.name(l10n, value),
                onNameChanged: (value) => setState(() => _name = value),
                errorRevealCount: _nameErrorReveal,
                footer: CreateUserStepFooter(
                  theme: theme,
                  colorScheme: colorScheme,
                  primaryLabel: l10n.auth_next,
                  onPrimary: _submitting ? null : _onNextFromBar,
                ),
              ),
              CreateUserStep2Birthdate(
                isActive: _stepIndex == 1 && !_pageTransitioning,
                animateEntrance: _stepIndex == 1 &&
                    !_pageTransitioning &&
                    _lastNavWasForward,
                birthdate: _birthdate,
                validate: (value) =>
                    CreateUserOnboardingValidation.birthdate(l10n, value),
                onBirthdateChanged: (value) =>
                    setState(() => _birthdate = value),
                errorRevealCount: _birthdateErrorReveal,
                footer: CreateUserStepFooter(
                  theme: theme,
                  colorScheme: colorScheme,
                  primaryLabel: birthdateValid && birthdateAgeYears != null
                      ? l10n.auth_createUser_birthdateAgeConfirm(
                          birthdateAgeYears,
                        )
                      : l10n.auth_createUser_complete,
                  onPrimary: birthdateValid && !_submitting ? _onComplete : null,
                  showSubmitting: _submitting,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

