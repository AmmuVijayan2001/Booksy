import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:tabbar_exmple/screens/signUp.dart';
import 'package:tabbar_exmple/screens/story.dart';
import 'favProvider.dart';
import 'recentlyPlayedProvider.dart';
import 'heart_icon_widget.dart';

class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  // Search and genre filter state for Tab 2
  String _searchQuery = '';
  String? _selectedGenre;
  final List<String> _genres = const [
    'mystery',
    'thriller',
    'horror',
    'historical fiction',
    'romance',
    'science fiction',
    'fantasy',
  ];
  final TextEditingController _searchController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _testFirebaseConnection();
  }

  Future<void> _testFirebaseConnection() async {
    try {
      // Check if Firebase is initialized
      if (Firebase.apps.isEmpty) {
        print('Firebase not initialized, skipping connection test');
        return;
      }

      // Test Firestore connection
      final testDoc =
          await FirebaseFirestore.instance.collection('books').limit(1).get();
      print(
          'Firebase connection test: Success! Found ${testDoc.docs.length} documents');
    } catch (e) {
      print('Firebase connection test failed: $e');
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: Colors.brown[900],
        appBar: AppBar(
          backgroundColor: Colors.brown[900],
          bottom: TabBar(
            dividerColor: Colors.transparent,
            indicatorSize: TabBarIndicatorSize.tab,
            indicator: BoxDecoration(
              borderRadius: BorderRadius.all(Radius.circular(20)),
              gradient: LinearGradient(
                colors: [Colors.amber[100]!, Colors.brown],
              ),
            ),
            tabs: [
              Tab(icon: Icon(Icons.home, color: Colors.white, size: 20)),
              Tab(
                  icon: Icon(Icons.chrome_reader_mode_outlined,
                      color: Colors.white, size: 20)),
              Tab(icon: Icon(Icons.favorite, color: Colors.white, size: 20)),
            ],
          ),
          actions: [
            GestureDetector(
              onTap: () {
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SignUpPage(),
                  ),
                );
              },
              child: const Icon(
                Icons.logout,
                size: 20,
                color: Colors.white,
              ),
            ),
            const SizedBox(width: 20),
          ],
        ),
        body: TabBarView(
          children: [
            // Tab 1: Recommendations
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    "Top recommendations for you",
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 20,
                        fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 15),
                  // Top recommendations horizontal list
                  SizedBox(
                    height: 230,
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('books')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return const Center(
                              child: Text('Error fetching data'));
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(
                            child: Text(
                              'No recommendations available',
                              style: TextStyle(color: Colors.white70),
                            ),
                          );
                        }

                        final docs = snapshot.data!.docs.take(10).toList();
                        return ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data =
                                docs[index].data() as Map<String, dynamic>;
                            final title = data['title'] ?? 'No title';
                            final image = data['image'] ?? '';
                            return GestureDetector(
                              onTap: () {
                                // Add to recently played when tapped
                                final recentlyPlayedProvider =
                                    Provider.of<RecentlyPlayedProvider>(context,
                                        listen: false);
                                recentlyPlayedProvider
                                    .addToRecentlyPlayed(data);

                                // Navigate to story page
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => StoryPage(
                                      title: data['title'] ?? 'No title',
                                      content: data['content'] ??
                                          'No content available',
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                width: 150,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: 160,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.black),
                                        image: image.isNotEmpty
                                            ? DecorationImage(
                                                image: NetworkImage(image),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                        color: image.isEmpty
                                            ? Colors.grey[300]
                                            : null,
                                      ),
                                      child: image.isEmpty
                                          ? const Center(
                                              child: Text(
                                                'No Image',
                                                style: TextStyle(
                                                  color: Colors.black54,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),

                  const SizedBox(height: 20),
                  // Recently played (horizontal)
                  Text(
                    "Recently played",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Consumer<RecentlyPlayedProvider>(
                    builder: (context, recentlyPlayedProvider, child) {
                      if (recentlyPlayedProvider.recentlyPlayed.isEmpty) {
                        return Container(
                          height: 100,
                          child: Center(
                            child: Text(
                              'No recently played books',
                              style: TextStyle(color: Colors.white70),
                            ),
                          ),
                        );
                      }

                      return SizedBox(
                        height: 230,
                        child: ListView.builder(
                          scrollDirection: Axis.horizontal,
                          itemCount:
                              recentlyPlayedProvider.recentlyPlayed.length,
                          itemBuilder: (context, index) {
                            final book =
                                recentlyPlayedProvider.recentlyPlayed[index];
                            final title = book['title'] ?? 'No title';
                            final image = book['image'] ?? '';
                            return GestureDetector(
                              onTap: () {
                                // Navigate to story page
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) => StoryPage(
                                      title: book['title'] ?? 'No title',
                                      content: book['content'] ??
                                          'No content available',
                                    ),
                                  ),
                                );
                              },
                              child: Container(
                                width: 150,
                                margin:
                                    const EdgeInsets.symmetric(horizontal: 10),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.center,
                                  children: [
                                    Container(
                                      height: 160,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(10),
                                        border: Border.all(color: Colors.black),
                                        image: image.isNotEmpty
                                            ? DecorationImage(
                                                image: NetworkImage(image),
                                                fit: BoxFit.cover,
                                              )
                                            : null,
                                        color: image.isEmpty
                                            ? Colors.grey[300]
                                            : null,
                                      ),
                                      child: image.isEmpty
                                          ? const Center(
                                              child: Text(
                                                'No Image',
                                                style: TextStyle(
                                                  color: Colors.black54,
                                                  fontSize: 14,
                                                ),
                                              ),
                                            )
                                          : null,
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      title,
                                      style: const TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        color: Colors.grey,
                                      ),
                                      textAlign: TextAlign.center,
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),

                  const SizedBox(height: 16),
                  Text(
                    "New releases",
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Expanded(
                    child: StreamBuilder<QuerySnapshot>(
                      stream: FirebaseFirestore.instance
                          .collection('books')
                          .snapshots(),
                      builder: (context, snapshot) {
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (snapshot.hasError) {
                          return const Center(
                              child: Text('Error fetching data'));
                        }
                        if (!snapshot.hasData || snapshot.data!.docs.isEmpty) {
                          return const Center(
                            child: Text(
                              'No new releases',
                              style: TextStyle(color: Colors.white70),
                            ),
                          );
                        }

                        final docs = snapshot.data!.docs.take(6).toList();
                        return GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 20,
                            childAspectRatio: 0.75,
                          ),
                          itemCount: docs.length,
                          itemBuilder: (context, index) {
                            final data =
                                docs[index].data() as Map<String, dynamic>;
                            final title = data['title'] ?? 'No title';
                            final author = data['author'] ?? 'Unknown';
                            final image = data['image'] ?? '';
                            return Card(
                              color: Colors.amber[100],
                              margin: const EdgeInsets.all(8.0),
                              child: Stack(
                                children: [
                                  Padding(
                                    padding: const EdgeInsets.all(8.0),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          title,
                                          style: const TextStyle(
                                            color: Colors.brown,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 6),
                                        Text(
                                          author,
                                          style: const TextStyle(
                                            color: Colors.brown,
                                            fontSize: 14,
                                          ),
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                        const SizedBox(height: 8),
                                        Expanded(
                                          child: image.isNotEmpty
                                              ? Image.network(
                                                  image,
                                                  fit: BoxFit.contain,
                                                  errorBuilder: (context, error,
                                                      stackTrace) {
                                                    return Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey[300],
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: const Icon(
                                                        Icons.error_outline,
                                                        size: 50,
                                                        color: Colors.grey,
                                                      ),
                                                    );
                                                  },
                                                )
                                              : Container(
                                                  decoration: BoxDecoration(
                                                    color: Colors.grey[300],
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                            8),
                                                  ),
                                                  child: const Icon(
                                                    Icons.image_not_supported,
                                                    size: 50,
                                                    color: Colors.grey,
                                                  ),
                                                ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  Positioned(
                                    top: 8,
                                    right: 8,
                                    child: HeartIconWidget(
                                      book: data,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            );
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Tab 2: Books from Firestore (search + genre filter)
            Padding(
              padding: const EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Search field (doesn't rebuild the stream)
                  ValueListenableBuilder<TextEditingValue>(
                    valueListenable: _searchController,
                    builder: (context, value, _) {
                      final hasText = value.text.isNotEmpty;
                      if (!hasText && _searchQuery.isNotEmpty) {
                        WidgetsBinding.instance.addPostFrameCallback((_) {
                          if (mounted) {
                            setState(() {
                              _searchQuery = '';
                            });
                          }
                        });
                      }
                      return TextField(
                        controller: _searchController,
                        onSubmitted: (submitted) {
                          setState(() {
                            _searchQuery = submitted;
                          });
                        },
                        style: const TextStyle(color: Colors.white),
                        decoration: InputDecoration(
                          hintText: 'Search by title or author',
                          hintStyle: const TextStyle(color: Colors.white70),
                          prefixIcon: IconButton(
                            icon:
                                const Icon(Icons.search, color: Colors.white70),
                            onPressed: () {
                              setState(() {
                                _searchQuery = _searchController.text;
                              });
                            },
                          ),
                          suffixIcon: hasText
                              ? IconButton(
                                  icon: const Icon(Icons.clear,
                                      color: Colors.white70),
                                  onPressed: () {
                                    _searchController.clear();
                                    setState(() {
                                      _searchQuery = '';
                                    });
                                  },
                                )
                              : null,
                          filled: true,
                          fillColor: Colors.brown[800],
                          contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 0),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      );
                    },
                  ),
                  const SizedBox(height: 12),

                  // Genre chips
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(right: 8.0),
                          child: ChoiceChip(
                            label: const Text('All'),
                            selected: _selectedGenre == null,
                            onSelected: (selected) {
                              setState(() {
                                _selectedGenre = null;
                              });
                            },
                            selectedColor: Colors.amber[200],
                          ),
                        ),
                        ..._genres.map((g) {
                          final isSelected = _selectedGenre == g;
                          return Padding(
                            padding: const EdgeInsets.only(right: 8.0),
                            child: ChoiceChip(
                              label: Text(g[0].toUpperCase() + g.substring(1)),
                              selected: isSelected,
                              onSelected: (selected) {
                                setState(() {
                                  _selectedGenre = selected ? g : null;
                                });
                              },
                              selectedColor: Colors.amber[200],
                            ),
                          );
                        }).toList(),
                      ],
                    ),
                  ),
                  const SizedBox(height: 12),

                  // Grid area backed by the stream
                  Expanded(
                    child: StreamBuilder<QuerySnapshot?>(
                      stream: Firebase.apps.isNotEmpty
                          ? FirebaseFirestore.instance
                              .collection('books')
                              .snapshots()
                          : Stream.value(null),
                      builder: (BuildContext context,
                          AsyncSnapshot<QuerySnapshot?> snapshot) {
                        if (snapshot.hasError) {
                          return Center(
                            child: Text(
                              'Error fetching data: ${snapshot.error}',
                              style: const TextStyle(color: Colors.white),
                              textAlign: TextAlign.center,
                            ),
                          );
                        }
                        if (snapshot.connectionState ==
                            ConnectionState.waiting) {
                          return const Center(
                              child: CircularProgressIndicator());
                        }
                        if (!snapshot.hasData || snapshot.data == null) {
                          return const Center(
                            child: Text(
                              'No data available',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          );
                        }

                        final books = snapshot.data!.docs;
                        if (books.isEmpty) {
                          return const Center(
                            child: Text(
                              'No books found',
                              style:
                                  TextStyle(color: Colors.white, fontSize: 16),
                            ),
                          );
                        }

                        // Local filtering for search and genre
                        final lowerQuery = _searchQuery.trim().toLowerCase();
                        final filteredBooks = books.where((doc) {
                          final data = doc.data() as Map<String, dynamic>;
                          final title =
                              (data['title'] ?? '').toString().toLowerCase();
                          final author =
                              (data['author'] ?? '').toString().toLowerCase();
                          final genre =
                              (data['genre'] ?? '').toString().toLowerCase();
                          final matchesQuery = lowerQuery.isEmpty
                              ? true
                              : title.contains(lowerQuery) ||
                                  author.contains(lowerQuery);
                          final matchesGenre = _selectedGenre == null
                              ? true
                              : genre == _selectedGenre;
                          return matchesQuery && matchesGenre;
                        }).toList();

                        if (filteredBooks.isEmpty) {
                          return const Center(
                            child: Text(
                              'No books match your filters',
                              style: TextStyle(color: Colors.white),
                            ),
                          );
                        }

                        return GridView.builder(
                          gridDelegate:
                              const SliverGridDelegateWithFixedCrossAxisCount(
                            crossAxisCount: 2,
                            crossAxisSpacing: 10,
                            mainAxisSpacing: 20,
                            childAspectRatio: 0.75,
                          ),
                          itemCount: filteredBooks.length,
                          itemBuilder: (context, index) {
                            final book = filteredBooks[index].data()
                                as Map<String, dynamic>;
                            final title = book['title'] ?? 'No title';
                            final image = book['image'] ?? '';

                            return GestureDetector(
                                onTap: () {
                                  final bookData = filteredBooks[index].data()
                                      as Map<String, dynamic>;

                                  // Add to recently played when tapped
                                  final recentlyPlayedProvider =
                                      Provider.of<RecentlyPlayedProvider>(
                                          context,
                                          listen: false);
                                  recentlyPlayedProvider
                                      .addToRecentlyPlayed(bookData);

                                  Navigator.push(
                                    context,
                                    MaterialPageRoute(
                                      builder: (context) => StoryPage(
                                        title: bookData['title'] ?? 'No title',
                                        content: bookData['content'] ??
                                            'No content available',
                                      ),
                                    ),
                                  );
                                },
                                child: Card(
                                  color: Colors.amber[100],
                                  margin: const EdgeInsets.all(8.0),
                                  child: Stack(
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.all(8.0),
                                        child: Column(
                                          mainAxisAlignment:
                                              MainAxisAlignment.center,
                                          children: [
                                            Text(
                                              title,
                                              style: const TextStyle(
                                                color: Colors.brown,
                                                fontSize: 20,
                                                fontWeight: FontWeight.bold,
                                              ),
                                              textAlign: TextAlign.center,
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            const SizedBox(height: 8.0),
                                            Expanded(
                                              child: image.isNotEmpty
                                                  ? Image.network(
                                                      image,
                                                      width: double.infinity,
                                                      fit: BoxFit.contain,
                                                      errorBuilder: (context,
                                                          error, stackTrace) {
                                                        return Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey[300],
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          child: const Icon(
                                                            Icons.error_outline,
                                                            size: 50,
                                                            color: Colors.grey,
                                                          ),
                                                        );
                                                      },
                                                      loadingBuilder: (context,
                                                          child,
                                                          loadingProgress) {
                                                        if (loadingProgress ==
                                                            null) return child;
                                                        return Container(
                                                          decoration:
                                                              BoxDecoration(
                                                            color: Colors
                                                                .grey[200],
                                                            borderRadius:
                                                                BorderRadius
                                                                    .circular(
                                                                        8),
                                                          ),
                                                          child: const Center(
                                                            child:
                                                                CircularProgressIndicator(),
                                                          ),
                                                        );
                                                      },
                                                    )
                                                  : Container(
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey[300],
                                                        borderRadius:
                                                            BorderRadius
                                                                .circular(8),
                                                      ),
                                                      child: const Icon(
                                                        Icons
                                                            .image_not_supported,
                                                        size: 50,
                                                        color: Colors.grey,
                                                      ),
                                                    ),
                                            ),
                                          ],
                                        ),
                                      ),
                                      Positioned(
                                        top: 8,
                                        right: 8,
                                        child: HeartIconWidget(
                                          book: book,
                                          size: 20,
                                        ),
                                      ),
                                    ],
                                  ),
                                ));
                          },
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),

            // Tab 3: Favorites
            Consumer<FavProvider>(
              builder: (context, favProvider, child) {
                return Center(
                  child: favProvider.likedBooks.isEmpty
                      ? const Center(
                          child: Text(
                            'No Liked Books',
                            style: TextStyle(color: Colors.white, fontSize: 16),
                          ),
                        )
                      : ListView.builder(
                          itemCount: favProvider.likedBooks.length,
                          itemBuilder: (context, index) {
                            final book = favProvider.likedBooks[index];
                            final image = book['image'] ?? '';
                            final title = book['title'] ?? 'No title';
                            final author = book['author'] ?? 'Unknown';
                            return Card(
                              color: Colors.white,
                              margin: const EdgeInsets.symmetric(
                                  vertical: 8.0, horizontal: 10),
                              child: ListTile(
                                leading: image.isNotEmpty
                                    ? Image.network(
                                        image,
                                        width: 100,
                                        height: 80,
                                        fit: BoxFit.contain,
                                        errorBuilder:
                                            (context, error, stackTrace) {
                                          return Container(
                                            width: 100,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[300],
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: const Icon(
                                              Icons.error_outline,
                                              size: 30,
                                              color: Colors.grey,
                                            ),
                                          );
                                        },
                                        loadingBuilder:
                                            (context, child, loadingProgress) {
                                          if (loadingProgress == null)
                                            return child;
                                          return Container(
                                            width: 100,
                                            height: 80,
                                            decoration: BoxDecoration(
                                              color: Colors.grey[200],
                                              borderRadius:
                                                  BorderRadius.circular(4),
                                            ),
                                            child: const Center(
                                              child: SizedBox(
                                                width: 20,
                                                height: 20,
                                                child:
                                                    CircularProgressIndicator(
                                                        strokeWidth: 2),
                                              ),
                                            ),
                                          );
                                        },
                                      )
                                    : null,
                                title: Text(
                                  title,
                                  style: TextStyle(
                                      color: Colors.black,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold),
                                ),
                                subtitle: Text(author),
                                trailing: HeartIconWidget(
                                  book: book,
                                  size: 24,
                                ),
                              ),
                            );
                          },
                        ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
