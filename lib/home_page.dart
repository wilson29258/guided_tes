import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:gd_library_2416/invoice/model/product.dart';
import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:flutter/services.dart';
import 'package:responsive_sizer/responsive_sizer.dart';
import 'package:uuid/uuid.dart';
import 'package:gd_library_2416/pdf_view.dart';

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key});

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  String id = const Uuid().v1();
  File? image;

  List<Product> products = [
    Product("Membership", 50000),
    Product("Books", 50000),
    Product("Pen", 50000),
    Product("Snacks", 50000),
    Product("Hamburger", 50000),
  ];

  int number = 0;

  String getTotal() => products
      .fold(
        0.0,
        (double prev, element) => prev + (element.price * element.amount),
      )
      .toStringAsFixed(2);

  String getPPN() => products
      .fold(
        0.0,
        (double prev, element) =>
            prev + ((element.price / 100 * element.ppnInPercent) * element.amount),
      )
      .toStringAsFixed(2);

  Future pickImage() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.gallery);

      if (image == null) return;

      final imageTemp = File(image.path);

      setState(() => this.image = imageTemp);
    } on PlatformException catch (e) {
      debugPrint("Failed to pick image: $e");
    }
  }

  Future pickImageC() async {
    try {
      final image = await ImagePicker().pickImage(source: ImageSource.camera);

      if (image == null) return;

      final imageTemp = File(image.path);

      setState(() => this.image = imageTemp);
    } on PlatformException catch (e) {
      debugPrint("Failed to pick image: $e");
    }
  }

  Container inputPersonalData() {
    return Container(
      margin: const EdgeInsets.all(20),
      child: Column(
        children: [

          const Text(
            "Fill This Form",
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
          ),

          const SizedBox(height: 20),

          ElevatedButton(
            onPressed: pickImageC,
            child: const Text("Pick Image from Camera"),
          ),

          ElevatedButton(
            onPressed: pickImage,
            child: const Text("Pick Image from Gallery"),
          ),

          const SizedBox(height: 10),

          image != null
              ? Image.file(image!)
              : const Text("No image selected"),

          TextField(
            controller: nameController,
            decoration: const InputDecoration(
              hintText: "Enter Your Name",
              labelText: "Name",
            ),
          ),

          TextField(
            controller: phoneController,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: "Enter Your Phone Number",
              labelText: "Phone Number",
            ),
          ),

          TextField(
            controller: addressController,
            decoration: const InputDecoration(
              hintText: "Enter Your Address",
              labelText: "Address",
            ),
          ),
        ],
      ),
    );
  }

  Padding inputProduct() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20),
      child: Column(
        children: [

          SizedBox(
            height: 200,
            child: ListView.builder(
              itemCount: products.length,
              itemBuilder: (context, index) {

                final currentProduct = products[index];

                return Row(
                  children: [

                    Expanded(child: Text(currentProduct.name)),

                    Expanded(
                      child: Text(
                        "Price: Rp ${currentProduct.price.toStringAsFixed(2)}",
                      ),
                    ),

                    Expanded(
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [

                          IconButton(
                            icon: const Icon(Icons.add),
                            onPressed: () {
                              setState(() => currentProduct.amount++);
                            },
                          ),

                          Text(currentProduct.amount.toString()),

                          IconButton(
                            icon: const Icon(Icons.remove),
                            onPressed: () {
                              setState(() => currentProduct.amount--);
                            },
                          ),

                        ],
                      ),
                    ),

                  ],
                );
              },
            ),
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("Total"),
              Text("Rp ${getTotal()}"),
            ],
          ),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text("PPN 11%"),
              Text("Rp ${getPPN()}"),
            ],
          ),

        ],
      ),
    );
  }

  Container buttonCreatePDF(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 20),
      child: ElevatedButton(
        onPressed: () {

          if (image == null ||
              nameController.text.isEmpty ||
              phoneController.text.isEmpty ||
              addressController.text.isEmpty) {

            showDialog(
              context: context,
              builder: (context) => AlertDialog(
                title: const Text("Warning"),
                content: const Text("Please fill in all the fields."),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(context),
                    child: const Text("OK"),
                  ),
                ],
              ),
            );

          } else {

            createPDF(
              nameController,
              phoneController,
              addressController,
              id,
              image!,
              context,
              products,
            );

            setState(() {
              id = const Uuid().v1();
            });

          }
        },
        child: const Text("Create PDF"),
      ),
    );
  }

  AppBar appBar(BuildContext context) {
    return AppBar(
      centerTitle: true,
      title: const Text("Modul Week 6 Library"),
    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(
      appBar: appBar(context),
      body: SingleChildScrollView(
        child: Column(
          children: [

            inputPersonalData(),

            const SizedBox(height: 20),

            const Text(
              "Buy Product",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),

            inputProduct(),

            buttonCreatePDF(context),

          ],
        ),
      ),
    );
  }
}