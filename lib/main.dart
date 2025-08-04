import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:oloflix_ap/firebase_options.dart';
import 'package:oloflix_ap/screens/all_movies_screen.dart';
import 'package:oloflix_ap/screens/dashboard_screen.dart';
import 'package:oloflix_ap/screens/genreslist.dart';
import 'package:oloflix_ap/screens/subscription_screen.dart';
import 'package:oloflix_ap/screens/transaction_screen.dart';
import 'package:oloflix_ap/screens/upcomingmovies.dart';
import 'package:oloflix_ap/screens/users_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Oloflix',
      theme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.black,
        colorScheme: const ColorScheme.dark(
          primary: Colors.red,
          secondary: Colors.redAccent,
        ),
        scaffoldBackgroundColor: Colors.black,
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.black,
          elevation: 0,
        ),
        textTheme: GoogleFonts.latoTextTheme(
          Theme.of(context).textTheme.apply(bodyColor: Colors.white),
        ),
        elevatedButtonTheme: ElevatedButtonThemeData(
          style: ButtonStyle(
            backgroundColor: WidgetStateProperty.all(Colors.red),
            foregroundColor: WidgetStateProperty.all(Colors.white),
            shape: WidgetStateProperty.all(RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            )),
            padding: WidgetStateProperty.all(
                const EdgeInsets.symmetric(vertical: 15, horizontal: 30)),
          ),
        ),
      ),
      home: const MyHomePage(title: 'Oloflix'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  int _selectedIndex = 0;
  final PageController _pageController = PageController();

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onMenuItemSelected(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.title,
        ),
        centerTitle: true,
      ),
      body: Row(
        children: <Widget>[
          Container(
            width: 250,
            color: Colors.black,
            child: ListView(
              padding: EdgeInsets.zero,
              children: <Widget>[
                const DrawerHeader(
                  decoration: BoxDecoration(
                    color: Colors.black,
                  ),
                  child: Text(
                    'Oloflix Menu',
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                    ),
                  ),
                ),
                _buildDrawerItem('Dashboard', Icons.dashboard, 0),
                _buildDrawerItem('Movies', Icons.movie, 1),
                _buildDrawerItem('Subscription Plan', Icons.subscriptions, 2),
                _buildDrawerItem('Genres', Icons.category, 3),
                _buildDrawerItem('Upcoming Movies', Icons.movie_filter, 4),
                _buildDrawerItem('Users', Icons.person, 5),
                _buildDrawerItem('Transactions', Icons.money, 6),
              ],
            ),
          ),
          Expanded(
            child: PageView(
              controller: _pageController,
              physics: const NeverScrollableScrollPhysics(),
              children: <Widget>[
                const DashboardScreen(),
                const AllMoviesScreen(),
                SubscriptionScreen(),
                const GenresListPage(),
                const UpcomingMovies(),
                const UsersScreen(),
                const TransactionScreen(),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildDrawerItem(String title, IconData icon, int index) {
    return ListTile(
      title: Text(title),
      leading: Icon(icon, color: Colors.red),
      selected: _selectedIndex == index,
      selectedTileColor: Colors.redAccent.withOpacity(0.2),
      onTap: () => _onMenuItemSelected(index),
    );
  }
}
