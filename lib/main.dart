import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'AddData.dart';
import 'Detail.dart';
import 'splash_screen.dart';

void main() {
  runApp(const MyAppRoot());
}

class MyAppRoot extends StatelessWidget {
  const MyAppRoot({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      home: const SplashScreen(),
      theme: ThemeData(
        scaffoldBackgroundColor: const Color(0xFFF6DBE2),

        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFC2D772),
          foregroundColor: Colors.black87,
          elevation: 0,
          centerTitle: true,
        ),

        floatingActionButtonTheme: const FloatingActionButtonThemeData(
          backgroundColor: Color(0xFFC2D772),
          foregroundColor: Colors.black,
        ),
      ),
    );
  }
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {

  Future<List> getData() async {
    final response = await http.get(
      Uri.parse("http://192.168.208.125/pegawai/getPegawai.php"),
    );

    return json.decode(response.body);
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "Data Pegawai",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      floatingActionButton: FloatingActionButton(
        child: const Icon(Icons.add),
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const AddData()),
          );
        },
      ),

      body: FutureBuilder<List>(
        future: getData(),
        builder: (context, snapshot) {

          if (snapshot.hasError) {
            return const Center(child: Text("Error"));
          }

          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }

          return ItemList(list: snapshot.data!);
        },
      ),
    );
  }
}

class ItemList extends StatelessWidget {

  final List list;
  const ItemList({super.key, required this.list});

  @override
  Widget build(BuildContext context) {

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: list.length,
      itemBuilder: (context, i) {

        String fotoUrl =
            "http://192.168.208.125/pegawai/uploads/${list[i]['foto']}";

        return Container(
          margin: const EdgeInsets.only(bottom: 12),
          decoration: BoxDecoration(
            color: const Color(0xFFF6FFD3),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black12,
                blurRadius: 5,
                offset: Offset(0, 3),
              ),
            ],
          ),

          child: ListTile(

            contentPadding: const EdgeInsets.all(12),

            leading: CircleAvatar(
              radius: 28,
              backgroundColor: const Color(0xFFF6C5C1),

              backgroundImage: (list[i]['foto'] != null &&
                      list[i]['foto'].toString().isNotEmpty)
                  ? NetworkImage(fotoUrl)
                  : null,

              child: (list[i]['foto'] == null ||
                      list[i]['foto'].toString().isEmpty)
                  ? const Icon(Icons.person, color: Colors.white)
                  : null,
            ),

            title: Text(
              list[i]['nama'],
              style: const TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),

            subtitle: Text(list[i]['posisi']),

            trailing: const Icon(Icons.arrow_forward_ios_rounded),

            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => Detail(list: list, index: i),
                ),
              );
            },
          ),
        );
      },
    );
  }
}