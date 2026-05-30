import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;

import 'EditData.dart';
import 'main.dart';

class Detail extends StatefulWidget {

  final List list;
  final int index;

  const Detail({
    super.key,
    required this.list,
    required this.index,
  });

  @override
  State<Detail> createState() => _DetailState();
}

class _DetailState extends State<Detail> {

  final Color pinkSoft = Color(0xfff6dbe2);
  final Color greenSoft = Color(0xffc2d772);
  final Color cream = Color(0xfff6ffd3);
  final Color peach = Color(0xfff6c5c1);

  Future deleteData() async {

    await http.post(
      Uri.parse(
        "http://192.168.208.125/pegawai/deleteData.php",
      ),
      body: {
        "id": widget.list[widget.index]['id'],
      },
    );
  }

  void confirm() {

    showDialog(
      context: context,
      builder: (context) {

        return AlertDialog(

          backgroundColor: cream,

          title: Text("Hapus Data?"),

          content: Text(
            "Data pegawai akan dihapus permanen.",
          ),

          actions: [

            TextButton(
              onPressed: () {
                Navigator.pop(context);
              },
              child: Text(
                "Batal",
                style: TextStyle(color: Colors.black),
              ),
            ),

            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: peach,
                foregroundColor: Colors.black,
              ),

              onPressed: () async {

                await deleteData();

                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(
                    builder: (_) => MyApp(),
                  ),
                );
              },

              child: Text("Hapus"),
            ),
          ],
        );
      },
    );
  }

  Widget infoCard(String title, String value) {

    return Container(
      margin: EdgeInsets.only(bottom: 15),
      padding: EdgeInsets.all(15),

      decoration: BoxDecoration(
        color: cream,
        borderRadius: BorderRadius.circular(15),
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Text(
            title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.black54,
            ),
          ),

          SizedBox(height: 5),

          Text(
            value,
            style: TextStyle(
              fontSize: 16,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    String fotoUrl =
        "http://192.168.208.125/pegawai/uploads/${widget.list[widget.index]['foto']}";

    return Scaffold(

      backgroundColor: pinkSoft,

      appBar: AppBar(
        title: Text("Detail Pegawai"),
        backgroundColor: greenSoft,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),

      body: ListView(
        padding: EdgeInsets.all(20),
        children: [

          Center(
            child: CircleAvatar(
              radius: 70,
              backgroundColor: peach,

              backgroundImage:
                  (widget.list[widget.index]['foto'] !=
                              null &&
                          widget.list[widget.index]['foto']
                              .toString()
                              .isNotEmpty)
                      ? NetworkImage(fotoUrl)
                      : null,

              child:
                  (widget.list[widget.index]['foto'] ==
                              null ||
                          widget.list[widget.index]['foto']
                              .toString()
                              .isEmpty)
                      ? Icon(
                          Icons.person,
                          size: 70,
                          color: Colors.white,
                        )
                      : null,
            ),
          ),

          SizedBox(height: 25),

          Center(
            child: Text(
              widget.list[widget.index]['nama'],
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),

          SizedBox(height: 30),

          infoCard(
            "Posisi",
            widget.list[widget.index]['posisi'],
          ),

          infoCard(
            "Gaji",
            "Rp ${widget.list[widget.index]['gaji']}",
          ),

          infoCard(
            "Latitude",
            widget.list[widget.index]['latitude'],
          ),

          infoCard(
            "Longitude",
            widget.list[widget.index]['longitude'],
          ),

          infoCard(
            "Alamat",
            widget.list[widget.index]['alamat'],
          ),

          SizedBox(height: 25),

          Row(
            children: [

              Expanded(
                child: ElevatedButton.icon(

                  style: ElevatedButton.styleFrom(
                    backgroundColor: greenSoft,
                    foregroundColor: Colors.black87,
                    padding: EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),

                  onPressed: () {

                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => EditData(
                          list: widget.list,
                          index: widget.index,
                        ),
                      ),
                    );
                  },

                  icon: Icon(Icons.edit),

                  label: Text(
                    "Edit",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),

              SizedBox(width: 15),

              Expanded(
                child: ElevatedButton.icon(

                  style: ElevatedButton.styleFrom(
                    backgroundColor: peach,
                    foregroundColor: Colors.black87,
                    padding: EdgeInsets.symmetric(
                      vertical: 14,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius:
                          BorderRadius.circular(15),
                    ),
                  ),

                  onPressed: confirm,

                  icon: Icon(Icons.delete),

                  label: Text(
                    "Delete",
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}