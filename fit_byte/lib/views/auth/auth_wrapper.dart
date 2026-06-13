import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers.dart';
import '../home/home_view.dart';
import '../splash/splash_view.dart';

class AuthWrapper extends ConsumerWidget {

  const AuthWrapper({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // We check user data persistence first for a smoother experience
    final user = ref.watch(userProvider);
    
    if (user != null) {
      return const HomeView();
    }
    
    return const SplashView();
  }


}
