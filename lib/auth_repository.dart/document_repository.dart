import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_docs_clone/auth_repository.dart/auth_repository.dart';
import 'package:google_docs_clone/constants.dart';
import 'package:google_docs_clone/models/document_model.dart';
import 'package:google_docs_clone/models/error_model.dart';
import 'package:http/http.dart';

final documentRespositoryProvider = Provider(
  (ref) => DocumentRepository(client: Client()),
);

final documentsProvider = FutureProvider.autoDispose<List<DocumentModel>>((
  ref,
) async {
  final user = ref.watch(userProvider);
  final token = user?.token;
  if (token == null || token.isEmpty) return [];
  final repo = ref.watch(documentRespositoryProvider);
  final ErrorModel result = await repo.getDocuments(token);
  if (result.error != null) {
    throw Exception(result.error);
  }
  final data = result.data as List<DocumentModel>;
  return data;
});

class DocumentRepository {
  final Client _client;
  DocumentRepository({required Client client}) : _client = client;

  Future<ErrorModel> createDocument(String token) async {
    ErrorModel error = ErrorModel(error: 'Some error occured.', data: null);
    try {
      var res = await _client.post(
        Uri.parse('$host/doc/create'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
        body: jsonEncode({'createdAt': DateTime.now().millisecondsSinceEpoch}),
      );

      switch (res.statusCode) {
        case 200:
          error = ErrorModel(
            error: null,
            data: DocumentModel.fromJson(res.body),
          );
          break;
        default:
          error = ErrorModel(error: res.body, data: null);
      }
    } catch (e) {
      error = ErrorModel(error: e.toString(), data: null);
    }

    return error;
  }

  void updateTitle({
    required String token,
    required String id,
    required String title,
  }) async {
    final res = await _client.post(
      Uri.parse('$host/doc/title'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'x-auth-token': token,
      },
      body: jsonEncode({"title": title, "id": id}),
    );
    print(res.body);
  }

  Future<ErrorModel> getDocuments(String token) async {
    ErrorModel error = ErrorModel(data: null);
    var res = await _client.get(
      Uri.parse('$host/docs/me'),
      headers: {
        'Content-Type': 'application/json; charset=UTF-8',
        'x-auth-token': token,
      },
    );
    switch (res.statusCode) {
      case 200:
        List<DocumentModel> documents = [];
        for (int i = 0; i < jsonDecode(res.body).length; i++) {
          // print(jsonDecode(res.body)[i]);
          documents.add(DocumentModel.fromMap(jsonDecode(res.body)[i]));
        }
        error = ErrorModel(error: null, data: documents);
        break;
      default:
        error = ErrorModel(error: res.body, data: null);
    }
    return error;
  }

  Future<ErrorModel> getDocumentById(String token, String id) async {
    ErrorModel error = ErrorModel(data: null);
    try {
      var res = await _client.get(
        Uri.parse('$host/docs/$id'),
        headers: {
          'Content-Type': 'application/json; charset=UTF-8',
          'x-auth-token': token,
        },
      );
      print('hello ${res.body}');
      switch (res.statusCode) {
        case 200:
          final document = DocumentModel.fromJson(res.body);
          error = ErrorModel(error: null, data: document);
          break;
        default:
          throw 'This document does not exist, please create a new one';
      }
    } catch (e) {
      error = ErrorModel(error: e.toString(), data: null);
    }
    return error;
  }
}
