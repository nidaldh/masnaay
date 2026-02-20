import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:stocktaking/auth_controller.dart';
import 'package:stocktaking/const/store_type.dart';
import 'package:stocktaking/screens/home_screen.dart'; // Import home screen

class CreateStoreScreen extends StatefulWidget {
  const CreateStoreScreen({super.key});

  @override
  _CreateStoreScreenState createState() => _CreateStoreScreenState();
}

class _CreateStoreScreenState extends State<CreateStoreScreen> {
  final TextEditingController storeNameController = TextEditingController();
  final AuthController authController = Get.find();

  StoreType? selectedStoreType;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('إنشاء متجر'),
        centerTitle: true,
        backgroundColor: Colors.blueAccent,
      ),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Card(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(15.0),
                side: const BorderSide(color: Colors.blueAccent, width: 2),
              ),
              elevation: 5,
              child: Padding(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text(
                      'أدخل تفاصيل المتجر',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 20),
                    TextField(
                      controller: storeNameController,
                      decoration: const InputDecoration(
                        labelText: 'اسم المتجر',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.store),
                      ),
                    ),
                    const SizedBox(height: 20),
                    DropdownButtonFormField<StoreType>(
                      value: selectedStoreType,
                      decoration: const InputDecoration(
                        labelText: 'نوع المتجر',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: StoreType.values.map((StoreType type) {
                        return DropdownMenuItem<StoreType>(
                          value: type,
                          child: Text(type.displayName),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setState(() {
                          selectedStoreType = value;
                        });
                      },
                    ),
                    const SizedBox(height: 20),
                    ElevatedButton(
                      onPressed: () async {
                        String storeName = storeNameController.text.trim();
                        if (selectedStoreType != null && storeName.isNotEmpty) {
                          await _createStore(storeName, selectedStoreType!);
                        } else {
                          Get.snackbar("خطأ", "يرجى ملء جميع الحقول.");
                        }
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blueAccent,
                        padding: const EdgeInsets.symmetric(
                            horizontal: 50, vertical: 15),
                        textStyle: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      child: const Text('إنشاء المتجر'),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _createStore(String storeName, StoreType storeType) async {
    User? user = FirebaseAuth.instance.currentUser;
    if (user != null) {
      DocumentReference storeRef =
          await FirebaseFirestore.instance.collection('stores').add({
        'user_id': user.uid,
        'store_name': storeName,
        'store_type': storeType.id, // Save the id of the store type
        'created_on': FieldValue.serverTimestamp(),
      });

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .update({
        'storeId': storeRef.id,
      });

      authController.storeId = storeRef.id;
        authController.storeRef =
            FirebaseFirestore.instance.collection('stores').doc(storeRef.id);
      final storeDoc = await authController.firestore
          .collection('stores')
          .doc(storeRef.id)
          .get();
      final storeData = storeDoc.data();
      storeType = StoreTypeExtension.fromId(storeData?['store_type'] ?? 0);
      Get.offAll(() => HomeScreen());
    }
  }
}
