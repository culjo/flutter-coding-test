import 'dart:async';

import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
      ),
      home: const SearchPage(),
    );
  }
}

/// Example of Search terms for the name you can use
/// "Leanne Graham"
/// "Ervin Howell"
/// "Clementine Bauch"
class SearchPage extends StatefulWidget {
  const SearchPage({super.key});

  @override
  State<SearchPage> createState() => _SearchPageState();
}

class _SearchPageState extends State<SearchPage> {
  final TextEditingController _controller = TextEditingController();

  List<dynamic> _results = [];

  int _latestSearchId = 0; // Prevents race conditions

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _onSearchChanged(String query) {
    _search(query.trim());

  }

  Future<void> _search(String query) async {
    setState(() {

    });

    final int searchId = ++_latestSearchId; // Unique ID for this request

    try {
      final response = await http
          .get(Uri.parse("https://jsonplaceholder.typicode.com/users"))
          .timeout(const Duration(seconds: 8));

      if (!mounted) return;


      if (response.statusCode == 200) {

        final List data = jsonDecode(response.body);

        final filtered = data
            .where((user) => user["name"].toString().contains(query))
            .toList();

        setState(() {
          _results = filtered;



        });
      } else {
        throw
        Exception("Error: ${response.statusCode}");
      }
    } catch (e) {
      if (!mounted) return;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text("User Search"), centerTitle: true,
      ),
      body: Column(
        children: [
          Padding(
            padding: EdgeInsets.all(8.0),
            child: TextField(
              controller: _controller,
              onChanged: _onSearchChanged,
              decoration: InputDecoration(hintText: "Type to search users...", prefixIcon: Icon(Icons.access_alarm),
                suffixIcon: _controller.text.isNotEmpty
                    ? IconButton(
                        icon: Icon(Icons.clear),
                        onPressed: () {
                          _controller.clear();
                          _onSearchChanged('');
                        },
                      )
                    : null,
                border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
