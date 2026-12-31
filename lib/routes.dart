import 'package:flutter/widgets.dart';
import 'package:couleur/screens/chat/chat_screen.dart';
import 'package:couleur/screens/login/login_screen.dart';
import 'package:couleur/screens/profile/profile_screen.dart';

abstract class Routes {
  static const chat = '/';
  static const login = '/login';
  static const profile = '/profile';
}

final Map<String, WidgetBuilder> appRoutes = {
  Routes.chat: (_) => const ChatScreen(),
  Routes.login: (_) => const LoginScreen(),
  Routes.profile: (_) => const ProfileScreen(),
};
