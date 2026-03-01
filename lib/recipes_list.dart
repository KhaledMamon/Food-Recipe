import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:food_recipe/favorite_recipes_list.dart';
import 'package:food_recipe/recipe_details.dart';
import 'package:food_recipe/sqlite.dart';

class Recipe extends StatefulWidget {
  const Recipe({super.key});

  @override
  State<Recipe> createState() => _RecipeState();
}

Future<Response> getreqest() async {
  final Dio dio = Dio();
  final response = await dio.get(
    'https://www.themealdb.com/api/json/v1/1/filter.php?c=Seafood#',
  );
  return response;
}

class _RecipeState extends State<Recipe> {
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();
  void openDrawer() => scaffoldKey.currentState!.openEndDrawer();

  List<bool> favoritesStatus = [];

  int currentIndex = 0;

  late Future<Response> _mealsFuture;

  Sqliteme sqlite = Sqliteme();

  Future<List<Map>> readData() async {
    List<Map> list = await sqlite.readData('''SELECT * FROM fevo''');

    return list;
  }

  @override
  void initState() {
    super.initState();
    _mealsFuture = getreqest();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // bottom navigation bar
      bottomNavigationBar: BottomNavigationBar(
        backgroundColor: const Color.fromARGB(255, 169, 169, 169),
        selectedItemColor: Colors.black,
        unselectedItemColor: Colors.black45,
        selectedFontSize: 20,
        unselectedFontSize: 17,
        iconSize: 25,
        currentIndex: currentIndex,
        onTap: (index) {
          if (index == currentIndex) {
            return;
          }
          setState(() {
            currentIndex = index;
          });
          if (index == 0) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => Recipe()),
            );
          } else if (index == 1) {
            Navigator.pushReplacement(
              context,
              MaterialPageRoute(builder: (context) => FevoFood()),
            );
          }
        },
        // elevation: 50,
        items: const [
          BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.favorite_outline),
            label: 'Favorites',
          ),
        ],
      ),
      key: scaffoldKey,
      backgroundColor: Colors.white,
      // drawer
      endDrawer: Drawer(
        width: 250,
        child: ListView(
          children: [
            const DrawerHeader(
              decoration: BoxDecoration(
                color: Color.fromARGB(255, 227, 227, 227),
              ),
              child: Text(
                'Drawer Header',
                style: TextStyle(
                  color: Color.fromARGB(255, 44, 44, 44),
                  fontSize: 24,
                ),
              ),
            ),
          ],
        ),
      ),

      body: ListView(
        padding: EdgeInsets.all(20),
        children: [
          // search bar and menu icon
          Row(
            children: [
              Expanded(
                child: TextField(
                  onSubmitted: (value) {
                    // print("onSubmitted: $value");
                  },
                  keyboardType: TextInputType.name,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                    prefixIcon: const Icon(Icons.search),
                    hintText: "Search",
                    filled: true,
                    fillColor: const Color.fromARGB(255, 236, 234, 234),
                  ),
                ),
              ),
              TextButton(
                onPressed: openDrawer,
                child: Icon(Icons.menu, size: 30, color: Colors.black),
              ),
            ],
          ),
          SizedBox(height: 20),

          FutureBuilder(
            future: _mealsFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else {
                Response response = snapshot.data as Response;
                final meals = response.data['meals'];
                if (favoritesStatus.length != meals.length) {
                  favoritesStatus = List.generate(
                    meals.length,
                    (index) => false,
                  );
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      leading: Text(
                        'Best Selling',
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      trailing: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: Colors.teal,
                          textStyle: TextStyle(fontSize: 17),
                        ),
                        child: Text('See All'),
                        onPressed: () => (),
                      ),
                    ),
                    SizedBox(height: 20),

                    GridView.builder(
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2, // Number of columns
                            crossAxisSpacing: 10.0, // Spacing between columns
                            mainAxisSpacing: 10.0, // Spacing between rows
                            mainAxisExtent: 180.0,
                          ),
                      itemCount: meals.length,
                      itemBuilder: (context, i) {
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Details(
                                  ni: i,
                                  isFavorite: favoritesStatus[i],
                                  onFavoriteToggle: () {
                                    setState(() {
                                      favoritesStatus[i] = !favoritesStatus[i];
                                    });
                                  },
                                ),
                              ),
                            );
                          },
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Stack(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(15),
                                    child: Image.network(
                                      meals[i]['strMealThumb'],
                                      width: 180,
                                      height: 130,
                                      fit: BoxFit.cover,
                                    ),
                                  ),

                                  Positioned(
                                    top: 10,
                                    right: 10,
                                    child: GestureDetector(
                                      onTap: () {},
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white.withOpacity(0.9),
                                          shape: BoxShape.circle,
                                          boxShadow: [
                                            BoxShadow(
                                              color: Colors.black12,
                                              blurRadius: 4,
                                              spreadRadius: 1,
                                            ),
                                          ],
                                        ),
                                        child: IconButton(
                                          icon: Icon(
                                            favoritesStatus[i]
                                                ? Icons.favorite
                                                : Icons.favorite_border,
                                            color: favoritesStatus[i]
                                                ? Colors.red
                                                : Colors.grey,
                                          ),
                                          onPressed: () async {
                                            setState(() {
                                              favoritesStatus[i] =
                                                  !favoritesStatus[i];
                                            });
                                            if (favoritesStatus[i]) {
                                              var result = await sqlite.insertData(
                                                '''INSERT INTO fevo (name, url) VALUES ("${meals[i]['strMeal']}", "${meals[i]['strMealThumb']}")''',
                                              );
                                              // print(result);
                                              return result;
                                            } else {
                                              var result = await sqlite.deleteData(
                                                '''DELETE FROM fevo WHERE name = "${meals[i]['strMeal']}"''',
                                              );
                                              // print(result);
                                              return result;
                                            }
                                          },
                                        ),
                                      ),
                                    ),
                                  ),
                                ],
                              ),

                              Padding(
                                padding: const EdgeInsets.all(8.0),
                                child: Text(
                                  meals[i]['strMeal'],
                                  // (snapshot.data as Response).data['meals'][i]['strMeal'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        );
                      },
                    ),
                  ],
                );
              }
            },
          ),
        ],
      ),
    );
  }
}
