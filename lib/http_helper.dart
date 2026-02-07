import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'movie.dart';

class HttpHelper {
  
final String _apiKey = '0798b406e94724495f45bd7e579820be';


  final String _urlBase = 'https://api.themoviedb.org/3';
  final String _language = 'en-US';

  Future<List<Movie>> getUpcoming() async {
    final uri = Uri.parse(
      '$_urlBase/movie/upcoming?api_key=$_apiKey&language=$_language',
    );

    final result = await http.get(uri);

    if (result.statusCode == HttpStatus.ok) {
      final jsonResponse = json.decode(result.body);
      final List moviesMap = jsonResponse['results'];
      return moviesMap.map((i) => Movie.fromJson(i)).toList().cast<Movie>();
    } else {
      return [];
    }
  }

  Future<List<Movie>> findMovies(String title) async {
    final query = Uri.encodeComponent(title); 
    final uri = Uri.parse(
      '$_urlBase/search/movie?api_key=$_apiKey&language=$_language&query=$query',
    );

    final result = await http.get(uri);

    if (result.statusCode == HttpStatus.ok) {
      final jsonResponse = json.decode(result.body);
      final List moviesMap = jsonResponse['results'];
      return moviesMap.map((i) => Movie.fromJson(i)).toList().cast<Movie>();
    } else {
      return [];
    }
  }
}
