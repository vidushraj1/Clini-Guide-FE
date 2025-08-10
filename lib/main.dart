import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'app.dart';
import 'providers/auth_provider.dart';
import 'providers/chat_provider.dart';
import 'providers/user_profile_provider.dart';
import 'data/repositories/auth_repository.dart';
import 'data/repositories/chat_repository.dart';
import 'data/repositories/user_repository.dart';
import 'data/repositories/feedback_repository.dart';
import 'data/datasources/auth_api_datasource.dart';
import 'data/datasources/chat_api_datasource.dart';
import 'data/datasources/user_api_datasource.dart';
import 'data/datasources/feedback_api_datasource.dart';
import 'data/datasources/api_client.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final ApiClient apiClient = ApiClient();

  runApp(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: apiClient),
        Provider<AuthApiDataSource>(create: (_) => AuthApiDataSource(apiClient)),
        Provider<ChatApiDataSource>(create: (_) => ChatApiDataSource(apiClient)),
        Provider<UserApiDataSource>(create: (_) => UserApiDataSource(apiClient)),
        Provider<FeedbackApiDataSource>(create: (_) => FeedbackApiDataSource(apiClient)),
        Provider<AuthRepository>(create: (ctx) => AuthRepositoryImpl(ctx.read<AuthApiDataSource>())),
        Provider<ChatRepository>(create: (ctx) => ChatRepositoryImpl(ctx.read<ChatApiDataSource>())),
        Provider<UserRepository>(create: (ctx) => UserRepositoryImpl(ctx.read<UserApiDataSource>())),
        Provider<FeedbackRepository>(create: (ctx) => FeedbackRepositoryImpl(ctx.read<FeedbackApiDataSource>())),
        ChangeNotifierProvider<AuthProvider>(create: (ctx) => AuthProvider(ctx.read<AuthRepository>())),
        ChangeNotifierProvider<UserProfileProvider>(
          create: (ctx) => UserProfileProvider(
            ctx.read<UserRepository>(),
            ctx.read<AuthProvider>(),
          ),
        ),

        ChangeNotifierProvider<ChatProvider>(
          create: (ctx) => ChatProvider(
            ctx.read<ChatRepository>(),
            ctx.read<FeedbackRepository>(),
            ctx.read<AuthProvider>(),
            userProfileProvider: ctx.read<UserProfileProvider>(),
          ),
        ),
      ],
      child: const MyApp(),
    ),
  );
}