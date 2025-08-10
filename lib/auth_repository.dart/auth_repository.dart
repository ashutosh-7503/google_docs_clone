import 'dart:convert';
// import 'dart:io';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_docs_clone/auth_repository.dart/local_storage_repository.dart';
import 'package:google_docs_clone/constants.dart';
import 'package:google_docs_clone/models/error_model.dart';
import 'package:google_docs_clone/models/user_model.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart';
import 'package:universal_platform/universal_platform.dart';

final authRepositoryProvider = Provider(
  (ref) => AuthRepository(
    gogleSignIn: GoogleSignIn.instance,
    client: Client(),
    localStorageRepository: LocalStorageRepository(),
  ),
);

final userProvider = StateProvider<UserModel?>((_) => null);

class AuthRepository {
  final GoogleSignIn _googleSignIn;
  final Client _client;
  final LocalStorageRepository _localStorageRepository;

  AuthRepository({
    required GoogleSignIn gogleSignIn,
    required Client client,
    required LocalStorageRepository localStorageRepository,
  }) : _googleSignIn = gogleSignIn,
       _client = client,
       _localStorageRepository = localStorageRepository;

  void initGoogle() async{
    await _googleSignIn.initialize(
        clientId:
            "970581351205-560ga5pp6tkktnm0bev14hoopjafgd36.apps.googleusercontent.com",
        serverClientId: UniversalPlatform.isAndroid || UniversalPlatform.isIOS
            ? "970581351205-pelt3ngpebtmq12lp26vq5mpa3db3254.apps.googleusercontent.com"
            : null,
      );
  }

  Future<ErrorModel> signInWithGoogle() async {
    ErrorModel error = ErrorModel(error: 'Some error occured.', data: null);
    try {
      final user = await _googleSignIn.authenticate(
        scopeHint: [
          'email',
          'https://www.googleapis.com/auth/userinfo.profile',
        ],
      );
      final userAcc = UserModel(
        email: user.email,
        name: user.displayName!,
        profilePic:
            user.photoUrl ??
            'https://cdn.pixabay.com/photo/2023/02/18/11/00/icon-7797704_1280.png',
        uid: '',
        token: '',
      );
      var res = await _client.post(
        Uri.parse('$host/api/signup'),
        body: userAcc.toJson(),
        headers: {'Content-Type': 'application/json; charset=UTF-8'},
      );

      // print(res.body);
      switch (res.statusCode) {
        case 200:
          final newUSer = userAcc.copyWith(
            uid: jsonDecode(res.body)['user']['_id'],
            token: jsonDecode(res.body)['token'],
          );
          // print(newUSer);
          error = ErrorModel(error: null, data: newUSer);
          _localStorageRepository.setToken(newUSer.token);
          break;
      }
      return error;
    } catch (e) {
      print(e);
      return ErrorModel(error: e.toString(), data: null);
    }
  }

  Future<ErrorModel> getUserData() async {
    ErrorModel error = ErrorModel(error: 'Some error occured.', data: null);
    try {
      String? token = await _localStorageRepository.getToken();
      if (token != null) {
        var res = await _client.get(
          Uri.parse('$host/'),
          headers: {
            'Content-Type': 'application/json; charset=UTF-8',
            'x-auth-token': token,
          },
        );

        if (res.statusCode == 200) {
          final newUser = UserModel.fromMap(
            jsonDecode(res.body)["user"],
          ).copyWith(token: token);
          error = ErrorModel(error: null, data: newUser);
          _localStorageRepository.setToken(newUser.token);
        }
      }
    } catch (e) {
      return ErrorModel(error: e.toString(), data: null);
    }
    return error;
  }

  void signOut() async {
    await _googleSignIn.signOut();
    _localStorageRepository.setToken('');
  }
}
