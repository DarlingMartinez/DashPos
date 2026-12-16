import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants/app_strings.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'features/auth/data/datasources/auth_remote_datasource.dart';
import 'features/auth/data/repositories/auth_repository_impl.dart';
import 'features/auth/domain/use_cases/get_current_session_use_case.dart';
import 'features/auth/domain/use_cases/login_use_case.dart';
import 'features/auth/domain/use_cases/logout_use_case.dart';
import 'features/auth/domain/use_cases/register_business_use_case.dart';
import 'features/auth/domain/use_cases/register_cashier_use_case.dart';
import 'features/auth/domain/use_cases/validate_invitation_code_use_case.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/auth/presentation/bloc/auth_event.dart';
import 'features/auth/presentation/bloc/auth_state.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final dataSource = AuthRemoteDataSourceImpl(
    firebaseAuth: FirebaseAuth.instance,
    firestore: FirebaseFirestore.instance,
  );
  final authRepository = AuthRepositoryImpl(dataSource);
  final authBloc = AuthBloc(
    getCurrentSessionUseCase: GetCurrentSessionUseCase(authRepository),
    loginUseCase: LoginUseCase(authRepository),
    registerBusinessUseCase: RegisterBusinessUseCase(authRepository),
    validateInvitationCodeUseCase: ValidateInvitationCodeUseCase(authRepository),
    registerCashierUseCase: RegisterCashierUseCase(authRepository),
    logoutUseCase: LogoutUseCase(authRepository),
  )..add(const AuthCheckRequested());

  runApp(DashPosApp(authBloc: authBloc));
}

class DashPosApp extends StatefulWidget {
  const DashPosApp({
    super.key,
    required this.authBloc,
    this.appRouter,
  });

  final AuthBloc authBloc;
  final AppRouter? appRouter;

  @override
  State<DashPosApp> createState() => _DashPosAppState();
}

class _DashPosAppState extends State<DashPosApp> {
  late final ValueNotifier<RouterAuthState> _authNotifier;
  late final AppRouter _appRouter;
  late final StreamSubscription<AuthState> _authSubscription;

  @override
  void initState() {
    super.initState();
    _authNotifier = widget.appRouter?.authNotifier ??
        ValueNotifier<RouterAuthState>(
          _mapStateToRouterAuth(widget.authBloc.state),
        );
    _appRouter = widget.appRouter ?? AppRouter(authNotifier: _authNotifier);
    _authSubscription = widget.authBloc.stream.listen((state) {
      _authNotifier.value = _mapStateToRouterAuth(state);
    });
  }

  @override
  void dispose() {
    _authSubscription.cancel();
    if (widget.appRouter == null) {
      _authNotifier.dispose();
    }
    super.dispose();
  }

  RouterAuthState _mapStateToRouterAuth(AuthState state) {
    if (state is AuthInitial) {
      return const RouterAuthState(isChecking: true);
    }
    if (state is AuthAuthenticated) {
      return RouterAuthState(
        isAuthenticated: true,
        role: state.session.user.role.value,
      );
    }
    return const RouterAuthState(isAuthenticated: false);
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider<AuthBloc>.value(
      value: widget.authBloc,
      child: BlocBuilder<AuthBloc, AuthState>(
        builder: (context, state) {
          final brandPrimary = state is AuthAuthenticated
              ? state.session.business.primaryColor
              : null;
          final brandSecondary = state is AuthAuthenticated
              ? state.session.business.secondaryColor
              : null;

          return MaterialApp.router(
            title: AppStrings.appName,
            debugShowCheckedModeBanner: false,
            theme: AppTheme.build(
              brandPrimaryHex: brandPrimary,
              brandSecondaryHex: brandSecondary,
            ),
            routerConfig: _appRouter.router,
          );
        },
      ),
    );
  }
}
