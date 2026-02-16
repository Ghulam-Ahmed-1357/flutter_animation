// import 'dart:developer';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';

class AuthorBookApi extends StatefulWidget {
  const AuthorBookApi({super.key});

  @override
  State<AuthorBookApi> createState() => _AuthorBookApiState();
}

class _AuthorBookApiState extends State<AuthorBookApi> {
  final dio = Dio();
  final baseUrl = 'http://192.168.10.174:8000/api';

  bool isLoading = false;
  bool isSending = false;
  List<AuthorModel> authors = [];

  TextEditingController authorName = TextEditingController();
  TextEditingController authorEmail = TextEditingController();
  TextEditingController bookTitle = TextEditingController();
  TextEditingController bookYear = TextEditingController();

  // Fetch all authors with their books
  Future<void> fetchAuthors() async {
    setState(() => isLoading = true);
    try {
      final resp = await dio.get('$baseUrl/authors', options: Options(headers: {'Accept': 'application/json'}));
      if (resp.statusCode == 200) {
        authors = AuthorModel.fromJsonToList(resp.data['data']);
        // log(authors.toString());
      }
    } catch (e) {
      print('Fetch error: $e');
    }
    setState(() => isLoading = false);
  }

  // Add author
  Future<void> addAuthor() async {
    setState(() => isSending = true);
    try {
      final resp = await dio.post('$baseUrl/authors',
          options: Options(headers: {'Accept': 'application/json'}),
          data: {'name': authorName.text, 'email': authorEmail.text});
      if (resp.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Author added successfully')));
        await getAuthorsWithBooks();
        authorName.clear();
        authorEmail.clear();
      }
    } catch (e) {
      print('Add author error: $e');
    }
    setState(() => isSending = false);
  }

 // Get books 
 Future<void> getAuthorsWithBooks() async {
  setState(() => isLoading = true);

  try {
    final response = await Dio().get(
      '$baseUrl/authors', // Laravel route: Route::get('/authors', [AuthorController::class, 'index']);
      options: Options(headers: {'Accept': 'application/json'}),
    );

    if (response.statusCode == 200 && response.data['data'] != null) {
      final List<AuthorModel> loadedAuthors =
          AuthorModel.fromJsonToList(response.data);
      setState(() {
        authors = loadedAuthors;
      });
    }
  } catch (e) {
    print('Fetch error: $e');
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Error fetching authors')),
    );
  } finally {
    setState(() => isLoading = false);
  }
}

  // Add Book
  Future<void> addBook(int authorId) async {
    setState(() => isSending = true);
    try {
      final resp = await dio.post('$baseUrl/books',
          options: Options(headers: {'Accept': 'application/json'}),
          data: {
            'title': bookTitle.text,
            'year': int.tryParse(bookYear.text) ?? 0,
            'auther_id': authorId
          });
      if (resp.statusCode == 201) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Book added')));
        await getAuthorsWithBooks();
      }
    } catch (e) {
      print('Add book error: $e');
    }
    setState(() => isSending = false);
  }

  // Delete author
  Future<void> deleteAuthor(int id) async {
    try {
      final resp = await dio.delete('$baseUrl/authors/$id', options: Options(headers: {'Accept': 'application/json'}));
      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Author deleted')));
        await getAuthorsWithBooks();
      }
    } catch (e) {
      print('Delete author error: $e');
    }
  }

  // Delete book
  Future<void> deleteBook(int id) async {
    try {
      final resp = await dio.delete('$baseUrl/books/$id', options: Options(headers: {'Accept': 'application/json'}));
      if (resp.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Book deleted')));
        await getAuthorsWithBooks();
      }
    } catch (e) {
      print('Delete book error: $e');
    }
  }

  @override
  void initState() {
    super.initState();
getAuthorsWithBooks();  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Authors & Books'), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddAuthorDialog(),
        child: Icon(Icons.add),
      ),
      body: RefreshIndicator(
        onRefresh: getAuthorsWithBooks,
        child: isLoading
            ? const Center(child: CircularProgressIndicator())
            : ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: authors.length,
                itemBuilder: (context, index) {
                  final author = authors[index];
                  return Card(
                    margin: EdgeInsets.only(bottom: 16),
                    child: ExpansionTile(
                      title: Text(author.name),
                      subtitle: Text(author.email),
                      trailing: IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteAuthor(author.id),
                      ),
                      children: [
                        ...author.books.map((book) => ListTile(
                              title: Text(book.title),
                              subtitle: Text('Year: ${book.year}'),
                              trailing: IconButton(
                                icon: Icon(Icons.delete, color: Colors.red),
                                onPressed: () => deleteBook(book.id),
                              ),
                            )),
                        TextButton.icon(
                          icon: Icon(Icons.add),
                          label: Text('Add Book'),
                          onPressed: () => _showAddBookDialog(author.id),
                        )
                      ],
                    ),
                  );
                },
              ),
      ),
    );
  }

  // Dialog to add author
  void _showAddAuthorDialog() {
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add Author'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: authorName, decoration: InputDecoration(hintText: 'Name')),
            SizedBox(height: 10),
            TextField(controller: authorEmail, decoration: InputDecoration(hintText: 'Email')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await addAuthor();
            },
            child: isSending ? CircularProgressIndicator() : Text('Save'),
          )
        ],
      ),
    );
  }

  // Dialog to add book
  void _showAddBookDialog(int authorId) {
    bookTitle.clear();
    bookYear.clear();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text('Add Book'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(controller: bookTitle, decoration: InputDecoration(hintText: 'Title')),
            SizedBox(height: 10),
            TextField(controller: bookYear, keyboardType: TextInputType.number, decoration: InputDecoration(hintText: 'Year')),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: Text('Cancel')),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              await addBook(authorId);
            },
            child: isSending ? CircularProgressIndicator() : Text('Add'),
          )
        ],
      ),
    );
  }
}


class AuthorModel {
  final int id;
  final String name;
  final String email;
  final List<BookModel> books;

  AuthorModel({
    required this.id,
    required this.name,
    required this.email,
    required this.books,
  });

  factory AuthorModel.fromJson(Map<String, dynamic> json) {
    return AuthorModel(
      id: json['id'],
      name: json['name'],
      email: json['email'],
      books: (json['book2s'] as List)
          .map((b) => BookModel.fromJson(b))
          .toList(),
    );
  }

  static List<AuthorModel> fromJsonToList(Map<String, dynamic> json) {
    final list = json['data'] as List;
    return list.map((e) => AuthorModel.fromJson(e)).toList();
  }
}

class BookModel {
  final int id;
  final String title;
  final String? description;
  final String? year;

  BookModel({
    required this.id,
    required this.title,
    this.description,
    this.year,
  });

  factory BookModel.fromJson(Map<String, dynamic> json) {
    return BookModel(
      id: json['id'],
      title: json['title'],
      description: json['description'],
      year: json['year'],
    );
  }
}
