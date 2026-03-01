import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:food_recipe/sqlite.dart';

class Details extends StatefulWidget {
  final bool isFavorite;
  final VoidCallback onFavoriteToggle;
  final int ni;
  const Details({
    super.key,
    required this.isFavorite,
    required this.onFavoriteToggle,
    required this.ni,
  });

  @override
  State<Details> createState() => _DetailsState();
}

Future<Response> getreqest() async {
  final Dio dio = Dio();
  final response = await dio.get(
    'https://www.themealdb.com/api/json/v1/1/filter.php?c=Seafood',
  );
  return response;
}

class _DetailsState extends State<Details> {
  late bool _isFavorite;

  Sqliteme sqlite = Sqliteme();

  @override
  void initState() {
    super.initState();
    _isFavorite = widget.isFavorite;
  }

  void _toggleFavorite() {
    setState(() {
      _isFavorite = !_isFavorite;
    });
    widget.onFavoriteToggle();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: FutureBuilder(
          future: getreqest(),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return Center(child: CircularProgressIndicator());
            } else {
              Response response = snapshot.data as Response;
              final meals = response.data['meals'];

              return Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: Icon(
                      _isFavorite ? Icons.favorite : Icons.favorite_border,
                      color: _isFavorite ? Colors.red : Colors.black,
                    ),
                    onPressed: () async {
                      _toggleFavorite();
                      if (_isFavorite) {
                        var result = await sqlite.insertData('''
                        INSERT INTO fevo (name, url) VALUES ("${meals[widget.ni]['strMeal']}", "${meals[widget.ni]['strMealThumb']}")
                        ''');
                        // print(result);
                        return result;
                      } else {
                        var result = await sqlite.deleteData('''  
                        DELETE FROM fevo WHERE name = "${meals[widget.ni]['strMeal']}"
                        ''');
                        return result;
                      }
                    },
                  ),
                  IconButton(onPressed: () {}, icon: Icon(Icons.play_arrow)),
                  IconButton(onPressed: () {}, icon: Icon(Icons.shopping_cart)),
                  IconButton(onPressed: () {}, icon: Icon(Icons.share)),
                ],
              );
            }
          },
        ),
      ),
      body: ListView(
        children: [
          FutureBuilder(
            future: getreqest(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else {
                Response response = snapshot.data as Response;
                final meals = response.data['meals'];

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Image.network(meals[widget.ni]['strMealThumb']),
                    Padding(
                      padding: const EdgeInsets.all(8.0),
                      child: Text(
                        meals[widget.ni]['strMeal'],
                        style: TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ), // placeholder
    );
  }
}
