import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:io';
import 'package:image_picker/image_picker.dart';

import 'main.dart';

class EditData extends StatefulWidget {
  final List list;
  final int index;

  const EditData({
    super.key,
    required this.list,
    required this.index,
  });

  @override
  State<EditData> createState() => _EditDataState();
}

class _EditDataState extends State<EditData> {

  late TextEditingController nama;
  late TextEditingController posisi;
  late TextEditingController gaji;

  File? _image;
  final picker = ImagePicker();

  final Color pinkSoft = Color(0xfff6dbe2);
  final Color greenSoft = Color(0xffc2d772);
  final Color cream = Color(0xfff6ffd3);
  final Color peach = Color(0xfff6c5c1);

  @override
  void initState() {
    super.initState();

    nama = TextEditingController(
      text: widget.list[widget.index]['nama'],
    );

    posisi = TextEditingController(
      text: widget.list[widget.index]['posisi'],
    );

    gaji = TextEditingController(
      text: widget.list[widget.index]['gaji'],
    );
  }

  Future pickImage() async {

    final picked = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  Future<String> uploadImage(File file) async {

    var request = http.MultipartRequest(
      "POST",
      Uri.parse("http://192.168.208.125/pegawai/upload.php"),
    );

    request.files.add(
      await http.MultipartFile.fromPath(
        "image",
        file.path,
      ),
    );

    await request.send();

    return file.path.split("/").last;
  }

  Future editData() async {

    String fileName =
        widget.list[widget.index]['foto'] ?? "";

    if (_image != null) {
      fileName = await uploadImage(_image!);
    }

    await http.post(
      Uri.parse(
        "http://192.168.208.125/pegawai/editPegawai.php",
      ),
      body: {
        "id": widget.list[widget.index]['id'],
        "namaPegawai": nama.text,
        "posisiPegawai": posisi.text,
        "gajiPegawai": gaji.text,
        "foto": fileName,
        "latitude":
            widget.list[widget.index]['latitude'] ?? "",
        "longitude":
            widget.list[widget.index]['longitude'] ?? "",
        "alamat":
            widget.list[widget.index]['alamat'] ?? "",
      },
    );
  }

  InputDecoration customInput(String label) {
    return InputDecoration(
      labelText: label,
      filled: true,
      fillColor: cream,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(15),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: pinkSoft,

      appBar: AppBar(
        title: Text("Edit Pegawai"),
        backgroundColor: greenSoft,
        foregroundColor: Colors.black87,
        elevation: 0,
      ),

      body: ListView(
        padding: EdgeInsets.all(20),
        children: [

          Center(
            child: Stack(
              children: [

                CircleAvatar(
                  radius: 65,
                  backgroundColor: peach,

                  backgroundImage: _image != null
                      ? FileImage(_image!)
                      : (widget.list[widget.index]['foto'] !=
                                  null &&
                              widget.list[widget.index]['foto']
                                  .toString()
                                  .isNotEmpty)
                          ? NetworkImage(
                              "http://192.168.208.125/pegawai/uploads/${widget.list[widget.index]['foto']}",
                            ) as ImageProvider
                          : null,

                  child: (_image == null &&
                          (widget.list[widget.index]['foto'] ==
                                  null ||
                              widget.list[widget.index]['foto']
                                  .toString()
                                  .isEmpty))
                      ? Icon(
                          Icons.person,
                          size: 60,
                          color: Colors.white,
                        )
                      : null,
                ),

                Positioned(
                  bottom: 0,
                  right: 0,
                  child: GestureDetector(
                    onTap: pickImage,
                    child: CircleAvatar(
                      backgroundColor: greenSoft,
                      child: Icon(
                        Icons.camera_alt,
                        color: Colors.black,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          SizedBox(height: 30),

          TextField(
            controller: nama,
            decoration: customInput("Nama Pegawai"),
          ),

          SizedBox(height: 15),

          TextField(
            controller: posisi,
            decoration: customInput("Posisi"),
          ),

          SizedBox(height: 15),

          TextField(
            controller: gaji,
            keyboardType: TextInputType.number,
            decoration: customInput("Gaji"),
          ),

          SizedBox(height: 30),

          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: greenSoft,
              foregroundColor: Colors.black87,
              padding: EdgeInsets.symmetric(vertical: 16),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15),
              ),
            ),

            onPressed: () async {

              await editData();

              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => MyApp(),
                ),
              );
            },

            child: Text(
              "Update Data",
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}