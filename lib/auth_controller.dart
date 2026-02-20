import 'package:get/get.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:stocktaking/const/common.dart';
import 'package:stocktaking/const/store_type.dart';
import 'package:stocktaking/screens/login_screen.dart';
import 'package:stocktaking/screens/home_screen.dart';
import 'package:stocktaking/screens/create_store_screen.dart';

class AuthController extends GetxController {
  static AuthController instance = Get.find();
  User? _user;
  FirebaseAuth auth = FirebaseAuth.instance;
  final FirebaseFirestore firestore = FirebaseFirestore.instance;
  late DocumentReference storeRef;
  String userRole = 'employee';
  bool isUserEnabled = false;
  String storeId = '';
  String storeName = appTitle;
  late StoreType storeType;

  @override
  void onReady() {
    super.onReady();
    _user = auth.currentUser;
    auth.userChanges().listen((User? user) {
      _user = user;
      _initialScreen(user);
    });
  }

  _initialScreen(User? user) {
    if (user == null) {
      Get.offAll(() => const LoginScreen());
    } else {
      _fetchUserDetails(user);
    }
  }

  Future<void> _fetchUserDetails(User? user) async {
    if (user == null) return;

    final userDoc = firestore.collection('users').doc(user.uid);
    final docSnapshot = await userDoc.get();

    if (docSnapshot.exists) {
      final data = docSnapshot.data();
      userRole = data?['role'] ?? 'employee';
      isUserEnabled = data?['enabled'] ?? false;
      storeId = data?['storeId'] ?? '';

      if (!isUserEnabled) {
        Get.snackbar("Access Denied", "Your account is not enabled.");
        await auth.signOut();
        return;
      }

      if (storeId.isEmpty) {
        Get.offAll(() => const CreateStoreScreen());
      } else {
        storeRef = FirebaseFirestore.instance.collection('stores').doc(storeId);
        final storeDoc =
            await firestore.collection('stores').doc(storeId).get();
        final storeData = storeDoc.data();
        storeType = StoreTypeExtension.fromId(storeData?['store_type'] ?? 0);
        storeName = storeData?['store_name'] ?? appTitle;

        Get.offAll(() => HomeScreen());
      }
    } else {
      userRole = 'employee';
      isUserEnabled = false;
      storeId = '';
      Get.offAll(() => const CreateStoreScreen());
    }
  }

  Future<void> signUpWithEmail(String email, String password) async {
    try {
      final UserCredential userCredential =
          await auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );
      await _createUserInFirestore(userCredential.user);
    } catch (e) {
      Get.snackbar("Sign Up Failed", e.toString());
    }
  }

  Future<void> loginWithEmail(String email, String password) async {
    try {
      final UserCredential userCredential =
          await auth.signInWithEmailAndPassword(
        email: email,
        password: password,
      );
      _fetchUserDetails(userCredential.user);
    } catch (e) {
      Get.snackbar("Login Failed", e.toString());
    }
  }

  Future<void> _createUserInFirestore(User? user) async {
    if (user == null) return;

    await firestore.collection('users').doc(user.uid).set({
      'email': user.email,
      'enabled': true,
      'id': user.uid,
      'name': user.email,
      'role': 'employee',
      'storeId': '',
    });
  }

  void signOut() async {
    await auth.signOut();
  }
}
