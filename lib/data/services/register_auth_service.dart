import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  Future<User?> registerUser({
    required UserModel userModel,
    required String password,
  }) async {
    try {
      UserCredential credential = await _auth.createUserWithEmailAndPassword(
        email: userModel.email,
        password: password,
      );

      User? firebaseUser = credential.user;

      if (firebaseUser != null) {
        // Lưu Firestore trước
        String uid = firebaseUser.uid;
        UserModel updatedUserModel = UserModel(
          id: uid,
          firstName: userModel.firstName,
          lastName: userModel.lastName,
          username: userModel.username,
          email: userModel.email,
          phone: userModel.phone,
        );

        await _firestore
            .collection("users")
            .doc(uid)
            .set(updatedUserModel.toMap());

        // Sau đó mới send email
        try {
          await firebaseUser.sendEmailVerification();
          print("✅ Verification email sent to ${firebaseUser.email}");
        } catch (emailError) {
          // User đã tạo thành công, chỉ email fail
          print("⚠️ Email send failed: $emailError");
          // Không throw - vẫn cho user đăng ký thành công
        }
      }

      return firebaseUser;
    } on FirebaseAuthException catch (e) {
      switch (e.code) {
        case 'email-already-in-use':
          throw Exception('Email này đã được sử dụng');
        case 'weak-password':
          throw Exception('Mật khẩu quá yếu');
        case 'invalid-email':
          throw Exception('Email không hợp lệ');
        default:
          throw Exception('Đăng ký thất bại: ${e.message}');
      }
    }
  }
}
