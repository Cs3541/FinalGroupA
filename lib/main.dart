import 'package:awesomejobs/models/account_info.dart';
import 'package:awesomejobs/presenters/auth_presenter.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import './notifications/local_notifications.dart';
import './notifications/notification_pool.dart';
import 'notifications/practice_reminders.dart';
import 'views/login_screen.dart';
import 'views/main_navigation_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  await initializeLocalNotifications();
  watchPracticeReminders();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    final presenter = AuthPresenter();

    return StreamBuilder<User?>(
      stream: presenter.authStateChanges(),
      builder: (context, authSnapshot) {
        final user = authSnapshot.data;

        if (user == null) {
          return _buildMaterialApp(
            theme: ThemeOption.dark,
            home: _resolveHomeScreen(authSnapshot)
          );
        }

          return StreamBuilder<ThemeOption>(
          stream: presenter.watchTheme(),
          builder: (context, themeSnapshot) {
            final currentTheme =
                themeSnapshot.data ??ThemeOption.dark;

            return _buildMaterialApp(
              theme: currentTheme,
              home: _resolveHomeScreen(authSnapshot),
            );
          },
        );
      }
    );
  }

 Widget _resolveHomeScreen(AsyncSnapshot<User?> snapshot) {
    if (snapshot.connectionState == ConnectionState.waiting) {
      return const SplashScreen();
    }
    if (snapshot.hasData) {
      return const MainNavigationScreen();
    }
    return const LoginScreen();
  }

  Widget _buildMaterialApp({
    required ThemeOption theme,
    required Widget home,
  }) {
    return MaterialApp(
      title: 'Jobs Market & Salaries',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: theme.seedColor,
          brightness: Brightness.light,
        ),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: theme.seedColor,
          brightness: Brightness.dark,
        ),
      ),
      themeMode: ThemeMode.system,
      home: home,
    );
  }

}

class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return Scaffold(
            body: Center(
              child: Text(
                'Awesome Jobs',
                style: TextStyle(
                  fontSize: 28,
                  color: colorScheme.onPrimaryContainer,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          );
        }

        if (snapshot.hasData) {
            scheduleAllNotifications();
            return const MainNavigationScreen();
        }

        return const LoginScreen();
      },
    );
  }
}

//class MyHomePage extends StatefulWidget {
//const MyHomePage({super.key, required this.title});

// This widget is the home page of your application. It is stateful, meaning
// that it has a State object (defined below) that contains fields that affect
// how it looks.

// This class is the configuration for the state. It holds the values (in this
// case the title) provided by the parent (in this case the App widget) and
// used by the build method of the State. Fields in a Widget subclass are
// always marked "final".

//final String title;

//@override
//State<MyHomePage> createState() => _MyHomePageState();
//}

//class _MyHomePageState extends State<MyHomePage> {
//int _counter = 0;

//  void _incrementCounter() {
//  setState(() {
// This call to setState tells the Flutter framework that something has
// changed in this State, which causes it to rerun the build method below
// so that the display can reflect the updated values. If we changed
// _counter without calling setState(), then the build method would not be
// called again, and so nothing would appear to happen.
//  _counter++;
//});
//}

//@override
//Widget build(BuildContext context) {
// This method is rerun every time setState is called, for instance as done
// by the _incrementCounter method above.
//
// The Flutter framework has been optimized to make rerunning build methods
// fast, so that you can just rebuild anything that needs updating rather
// than having to individually change instances of widgets.
//return Scaffold(
//appBar: AppBar(
// TRY THIS: Try changing the color here to a specific color (to
// Colors.amber, perhaps?) and trigger a hot reload to see the AppBar
// change color while the other colors stay the same.
//backgroundColor: Theme.of(context).colorScheme.inversePrimary,
// Here we take the value from the MyHomePage object that was created by
// the App.build method, and use it to set our appbar title.
//  title: Text(widget.title),
//),
//body: Center(
// Center is a layout widget. It takes a single child and positions it
// in the middle of the parent.
//child: Column(
// Column is also a layout widget. It takes a list of children and
// arranges them vertically. By default, it sizes itself to fit its
// children horizontally, and tries to be as tall as its parent.
//
// Column has various properties to control how it sizes itself and
// how it positions its children. Here we use mainAxisAlignment to
// center the children vertically; the main axis here is the vertical
// axis because Columns are vertical (the cross axis would be
// horizontal).
//
// TRY THIS: Invoke "debug painting" (choose the "Toggle Debug Paint"
// action in the IDE, or press "p" in the console), to see the
// wireframe for each widget.
//mainAxisAlignment: .center,
//children: [
//const Text('You have pushed the button this many times:'),
//  Text(
//  '$_counter',
//style: Theme.of(context).textTheme.headlineMedium,
//     ),
// ],
//),
//),
//floatingActionButton: FloatingActionButton(
//onPressed: _incrementCounter,
//tooltip: 'Increment',
//child: const Icon(Icons.add),
//),
//);
//}
//}
