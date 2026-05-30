import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:io';

import 'package:image_picker/image_picker.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';

import 'main.dart';

class AddData extends StatefulWidget {
  const AddData({super.key});

  @override
  State<AddData> createState() => _AddDataState();
}

class _AddDataState extends State<AddData> {

  TextEditingController nama = TextEditingController();
  TextEditingController posisi = TextEditingController();
  TextEditingController gaji = TextEditingController();

  File? _image;
  final picker = ImagePicker();

  double? latitude;
  double? longitude;
  String? alamat;

  bool isLoading = false;

  Future pickImage(ImageSource source) async {
    final picked = await picker.pickImage(source: source);

    if (picked != null) {
      setState(() {
        _image = File(picked.path);
      });
    }
  }

  Future getLocation() async {

    bool serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    LocationPermission permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    Position position = await Geolocator.getCurrentPosition();

    latitude = position.latitude;
    longitude = position.longitude;

    List<Placemark> placemarks =
        await placemarkFromCoordinates(latitude!, longitude!);

    Placemark place = placemarks.first;

    setState(() {
      alamat =
          "${place.subLocality}, ${place.locality}, ${place.administrativeArea}";
    });
  }

  Future addData() async {

    setState(() => isLoading = true);

    String fileName = "";

    if (_image != null) {

      var request = http.MultipartRequest(
        "POST",
        Uri.parse("http://192.168.208.125/pegawai/upload.php"),
      );

      request.files.add(
        await http.MultipartFile.fromPath("image", _image!.path),
      );

      await request.send();

      fileName = _image!.path.split("/").last;
    }

    await http.post(
      Uri.parse("http://192.168.208.125/pegawai/addPegawai.php"),
      body: {
        "namaPegawai": nama.text,
        "posisiPegawai": posisi.text,
        "gajiPegawai": gaji.text,
        "foto": fileName,
        "latitude": latitude.toString(),
        "longitude": longitude.toString(),
        "alamat": alamat ?? "",
      },
    );

    setState(() => isLoading = false);
  }

  @override
  void initState() {
    super.initState();
    getLocation();
  }

  Widget inputField(
    TextEditingController controller,
    String label,
  ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 15),
      child: TextField(
        controller: controller,
        decoration: InputDecoration(
          filled: true,
          fillColor: const Color(0xFFF6FFD3),
          labelText: label,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text("Tambah Pegawai"),
      ),

      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [

          inputField(nama, "Nama"),
          inputField(posisi, "Posisi"),
          inputField(gaji, "Gaji"),

          const SizedBox(height: 10),

          Row(
            children: [

              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC2D772),
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () => pickImage(ImageSource.camera),
                  icon: const Icon(Icons.camera_alt),
                  label: const Text("Kamera"),
                ),
              ),

              const SizedBox(width: 10),

              Expanded(
                child: ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFF6C5C1),
                    foregroundColor: Colors.black,
                  ),
                  onPressed: () => pickImage(ImageSource.gallery),
                  icon: const Icon(Icons.image),
                  label: const Text("Galeri"),
                ),
              ),
            ],
          ),

          const SizedBox(height: 15),

          _image != null
              ? ClipRRect(
                  borderRadius: BorderRadius.circular(15),
                  child: Image.file(_image!, height: 180),
                )
              : const Text("Belum ada foto"),

          const SizedBox(height: 15),

          Container(
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: const Color(0xFFF6FFD3),
              borderRadius: BorderRadius.circular(15),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text("📍 $alamat"),
                const SizedBox(height: 5),
                Text("Lat: $latitude"),
                Text("Lng: $longitude"),
              ],
            ),
          ),

          const SizedBox(height: 25),

          isLoading
              ? const Center(child: CircularProgressIndicator())
              : ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFC2D772),
                    foregroundColor: Colors.black,
                    padding: const EdgeInsets.all(15),
                  ),
                  onPressed: () async {

                    await addData();

                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const MyApp(),
                      ),
                    );
                  },
                  child: const Text(
                    "Simpan",
                    style: TextStyle(fontSize: 16),
                  ),
                ),
        ],
      ),
    );
  }
}