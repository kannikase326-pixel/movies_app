import 'package:flutter/material.dart';
import 'http_helper.dart';
import 'movie.dart';
import 'movie_detail.dart';

enum ViewMode { list, grid }

class MovieList extends StatefulWidget {
  const MovieList({super.key});

  @override
  State<MovieList> createState() => _MovieListState();
}

class _MovieListState extends State<MovieList> {
  final String posterBaseGrid = 'https://image.tmdb.org/t/p/w500/';
  final String posterBaseCard = 'https://image.tmdb.org/t/p/w342/';
  final String iconBaseList = 'https://image.tmdb.org/t/p/w92/';
  final String defaultImage =
      'https://images.freeimages.com/images/large-previews/5eb/movie-clapboard-1184339.jpg';

  late HttpHelper helper;

  List<Movie> movies = [];
  bool isLoading = true;

  ViewMode viewMode = ViewMode.list; 
  bool isSearching = false;

  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    helper = HttpHelper();
    initialize();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    super.dispose();
  }

  Future<void> initialize() async {
    setState(() => isLoading = true);
    final data = await helper.getUpcoming();
    setState(() {
      movies = data;
      isLoading = false;
    });
  }

  Future<void> search(String text) async {
    final query = text.trim();
    if (query.isEmpty) return;
    setState(() => isLoading = true);
    final data = await helper.findMovies(query);
    setState(() {
      movies = data;
      isLoading = false;
    });
  }

  void clearSearch() {
    _searchCtrl.clear();
    setState(() => isSearching = false);
    initialize();
  }

  
  Widget posterImage(
    String url, {
    int? cacheWidth,
  }) {
    return Image.network(
      url,
      fit: BoxFit.cover,
      filterQuality: FilterQuality.high,
      cacheWidth: cacheWidth,
      errorBuilder: (_, __, ___) => Image.network(
        defaultImage,
        fit: BoxFit.cover,
        filterQuality: FilterQuality.high,
        cacheWidth: cacheWidth,
      ),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return const Center(child: CircularProgressIndicator(strokeWidth: 2));
      },
    );
  }

  
  PreferredSizeWidget buildTopBar() {
    return AppBar(
      toolbarHeight: 64,
      titleSpacing: 12,
      title: Row(
        children: [
          const Text(
            'Movie',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.1,
            ),
          ),
          const SizedBox(width: 14),

          
          Expanded(
            child: Align(
              alignment: Alignment.centerLeft,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 720),
                child: Container(
                  height: 42,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: const [
                      BoxShadow(
                        blurRadius: 8,
                        offset: Offset(0, 2),
                        color: Colors.black12,
                      )
                    ],
                  ),
                  child: Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _searchCtrl,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (v) => search(v),
                          onChanged: (v) => setState(
                              () => isSearching = v.trim().isNotEmpty),
                          decoration: const InputDecoration(
                            hintText: 'พิมพ์ชื่อหนัง...',
                            border: InputBorder.none,
                            contentPadding:
                                EdgeInsets.symmetric(horizontal: 12),
                          ),
                        ),
                      ),

                      
                      SizedBox(
                        height: 42,
                        width: 52,
                        child: Material(
                          color: const Color.fromARGB(181, 66, 244, 208),
                          child: InkWell(
                            onTap: () => search(_searchCtrl.text),
                            child: const Icon(Icons.search, color: Colors.white),
                          ),
                        ),
                      ),


IconButton(
  tooltip: 'List',
  onPressed: () => setState(() => viewMode = ViewMode.list),
  icon: Icon(
    Icons.view_list,
    color: viewMode == ViewMode.list ? const Color.fromARGB(188, 142, 227, 170) : Colors.black54,
  ),
  padding: EdgeInsets.zero,
  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
),

IconButton(
  tooltip: 'Grid',
  onPressed: () => setState(() => viewMode = ViewMode.grid),
  icon: Icon(
    Icons.grid_view,
    color: viewMode == ViewMode.grid ? const Color.fromARGB(255, 191, 252, 219) : Colors.black54,
  ),
  padding: EdgeInsets.zero,
  constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
),

if (isSearching)
  IconButton(
    tooltip: 'ล้างการค้นหา',
    onPressed: clearSearch,
    icon: const Icon(Icons.close),
    padding: EdgeInsets.zero,
    constraints: const BoxConstraints(minWidth: 40, minHeight: 40),
  ),


                 
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  Widget buildMovieListTile(Movie movie) {
    final img = (movie.posterPath != null)
        ? (iconBaseList + movie.posterPath!)
        : defaultImage;

    return Card(
      elevation: 2,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      child: ListTile(
        leading: CircleAvatar(backgroundImage: NetworkImage(img), radius: 22),
        title: Text(movie.title),
        subtitle: Text(
          'Released: ${movie.releaseDate} • Vote: ${movie.voteAverage.toStringAsFixed(1)}',
        ),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => MovieDetail(movie)),
          );
        },
      ),
    );
  }

  
  Widget buildMoviePosterCard(Movie movie, {required String baseUrl}) {
    final posterUrl = (movie.posterPath != null)
        ? (baseUrl + movie.posterPath!)
        : defaultImage;

    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => MovieDetail(movie)),
        );
      },
      child: ClipRRect(
        borderRadius: BorderRadius.circular(16),
        child: Stack(
          children: [
            Positioned.fill(
              child: posterImage(
                posterUrl,
                cacheWidth: baseUrl.contains('w500') ? 700 : 520,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                padding: const EdgeInsets.all(10),
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Colors.transparent, Colors.black87],
                  ),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      movie.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '⭐ ${movie.voteAverage.toStringAsFixed(1)} • ${movie.releaseDate}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style:
                          const TextStyle(color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }


  Widget buildTrendingHorizontal() {
    final top = movies.take(12).toList();

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'กำลังฮิต',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w900),
          ),
          const SizedBox(height: 10),
          SizedBox(
            height: 300,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: top.length,
              separatorBuilder: (_, __) => const SizedBox(width: 12),
              itemBuilder: (_, i) => SizedBox(
                width: 200,
                child: buildMoviePosterCard(top[i], baseUrl: posterBaseCard),
              ),
            ),
          ),
        ],
      ),
    );
  }

  
  Widget buildGrid() {
    return LayoutBuilder(
      builder: (context, c) {
        int cross = 2;
        if (c.maxWidth >= 1100) cross = 6;
        else if (c.maxWidth >= 900) cross = 5;
        else if (c.maxWidth >= 700) cross = 4;
        else if (c.maxWidth >= 520) cross = 3;

        return GridView.builder(
          padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: cross,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 2 / 3,
          ),
          itemCount: movies.length,
          itemBuilder: (_, i) =>
              buildMoviePosterCard(movies[i], baseUrl: posterBaseGrid),
        );
      },
    );
  }

  Widget buildGridPage() {
    return SingleChildScrollView(
      child: Column(
        children: [
          buildTrendingHorizontal(),
          buildGrid(),
        ],
      ),
    );
  }

  Widget buildBody() {
    if (isLoading) return const Center(child: CircularProgressIndicator());
    if (movies.isEmpty) return const Center(child: Text('No movies found'));

    if (viewMode == ViewMode.list) {
      return ListView.builder(
        itemCount: movies.length,
        itemBuilder: (_, i) => buildMovieListTile(movies[i]),
      );
    }
    return buildGridPage();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: buildTopBar(),
      body: buildBody(),
    );
  }
}
