import 'package:flutter/material.dart';
import 'package:food_recipe/recipe_details.dart';
import 'package:food_recipe/recipes_list.dart';
import 'package:food_recipe/sqlite.dart';

class FevoFood extends StatefulWidget {
  const FevoFood({super.key});

  @override
  State<FevoFood> createState() => _FevoFoodState();
}

class _FevoFoodState extends State<FevoFood> {
  GlobalKey<ScaffoldState> scaffoldKey = GlobalKey();
  void openDrawer() => scaffoldKey.currentState!.openEndDrawer();

  int currentIndex = 0;

  Sqliteme sqlite = Sqliteme();

  late Future<dynamic> _favoritesFuture;

  @override
  void initState() {
    super.initState();
    _favoritesFuture = sqlite.readData('''SELECT * FROM fevo''');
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
          // if (index == currentIndex) {
          //   return;
          // }

          setState(() {
            currentIndex = index;
          });
          if (index == 0) {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => Recipe()),
            );
          } else if (index == 1) {
            Navigator.push(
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
              IconButton(
                onPressed: () {},
                icon: Icon(Icons.search, size: 30, color: Colors.black),
              ),
              Spacer(),
              Text(
                'Favorite Recipes',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Colors.black,
                ),
              ),
              Spacer(),
              TextButton(
                onPressed: openDrawer,
                child: Icon(Icons.menu, size: 30, color: Colors.black),
              ),
            ],
          ),
          SizedBox(height: 20),

          FutureBuilder(
            future: _favoritesFuture,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError ||
                  !snapshot.hasData ||
                  (snapshot.data as List).isEmpty) {
                return Center(
                  child: Text('No favorites yet. Add some from the Home page!'),
                );
              } else {
                final favorites = snapshot.data as List<Map>;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    GridView.builder(
                      shrinkWrap: true,
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10.0,
                            mainAxisSpacing: 10.0,
                            mainAxisExtent: 180.0,
                          ),
                      itemCount: favorites.length,
                      itemBuilder: (context, i) {
                        return InkWell(
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => Details(
                                  ni: i,
                                  isFavorite: true,
                                  onFavoriteToggle: () {
                                    setState(() {});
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
                                      favorites[i]['url'],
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
                                            Icons.favorite,
                                            color: Colors.red,
                                          ),
                                          onPressed: () async {
                                            await sqlite.deleteData(
                                              '''DELETE FROM fevo WHERE name = "${favorites[i]['name']}"''',
                                            );
                                            setState(() {
                                              _favoritesFuture = sqlite
                                                  .readData(
                                                    '''SELECT * FROM fevo''',
                                                  );
                                            });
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
                                  favorites[i]['name'],
                                  style: TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.w500,
                                  ),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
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
