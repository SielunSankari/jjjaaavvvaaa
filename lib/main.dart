import 'package:chat_app/app_service.dart';
import 'package:chat_app/components/decoder_screen.dart';
import 'package:chat_app/components/help_screen.dart';
import 'package:chat_app/bot_chat_page.dart';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:provider/provider.dart' as provider;

import 'chat_page.dart';
import 'home_page.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Supabase.initialize(
    url: 'https://prctsahvrciaeuzuqvct.supabase.co',
    anonKey: 'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6InByY3RzYWh2cmNpYWV1enVxdmN0Iiwicm9sZSI6ImFub24iLCJpYXQiOjE3NjI0NTA4MDAsImV4cCI6MjA3ODAyNjgwMH0.tMENqmDS-SAI4ugN_P80lDNqdYcDHHVsoiouvrUub10',
  );

  runApp(
    provider.MultiProvider(
      providers: [
        provider.ChangeNotifierProvider<AppService>(
          create: (_) => AppService(),
        )
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.indigo,
      ),
      home: const HomePage(),
      routes: {
        '/chat': (_) => const ChatPage(),
        '/decoder_screen': (context) => const DecoderScreen(),
        '/help_screen': (context) => const HelpScreen(),
        '/bot': (_) => const BotChatPage(),

      },
    );
  }
}
