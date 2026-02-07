import 'package:flutter/material.dart';
import 'movie_list.dart';

void main() => runApp(const MyMovies());

class MyMovies extends StatelessWidget {
  const MyMovies({super.key});

  @override
  Widget build(BuildContext context) {
    const bg = Color.fromARGB(255, 184, 248, 245);        
    const primary = Color.fromARGB(255, 34, 240, 116);  

    final scheme = ColorScheme.fromSeed(seedColor: primary).copyWith(
      background: bg,
      surface: bg,
    );

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'My Movies',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,

        scaffoldBackgroundColor: bg,

        appBarTheme: const AppBarTheme(
          backgroundColor: bg,
          foregroundColor: Colors.black87,
          elevation: 0,
        ),


      ),
      home: const MovieList(),
    );
  }
}
