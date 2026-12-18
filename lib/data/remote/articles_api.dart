import 'dart:convert';

import 'package:http/http.dart' as http;

import '../../core/app_constants.dart';
import '../../core/app_strings.dart';
import '../../models/article.dart';

class ApiException implements Exception {
  const ApiException(this.statusCode);

  final int statusCode;

  @override
  String toString() => 'ApiException: HTTP $statusCode';
}

class ArticlesApi {
  ArticlesApi({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  Future<List<Article>> fetchArticles() async {
    final response = await _client
        .get(Uri.parse(AppConstants.apiUrl))
        .timeout(AppConstants.requestTimeout);

    if (response.statusCode != AppConstants.statusOk) {
      throw ApiException(response.statusCode);
    }

    final posts = json.decode(utf8.decode(response.bodyBytes)) as List<dynamic>;
    return posts
        .map((post) => _articleFromPost(post as Map<String, dynamic>))
        .toList();
  }

  /// Нова стаття (немає remoteId) -> POST, існуюча -> PUT.
  Future<void> uploadArticle(Article article) async {
    final remoteId = article.remoteId;
    final headers = {
      AppConstants.contentTypeHeader: AppConstants.jsonContentType,
    };
    final body = json.encode(article.toJson());

    final http.Response response;
    if (remoteId == null) {
      response = await _client
          .post(Uri.parse(AppConstants.apiUrl), headers: headers, body: body)
          .timeout(AppConstants.requestTimeout);
    } else {
      response = await _client
          .put(
            Uri.parse('${AppConstants.apiUrl}/$remoteId'),
            headers: headers,
            body: body,
          )
          .timeout(AppConstants.requestTimeout);
    }

    final isSuccess = response.statusCode == AppConstants.statusOk ||
        response.statusCode == AppConstants.statusCreated;
    if (!isSuccess) throw ApiException(response.statusCode);
  }

  Article _articleFromPost(Map<String, dynamic> post) {
    return Article(
      remoteId: post[JsonKeys.postId] as int,
      title: post[JsonKeys.postTitle] as String,
      content: post[JsonKeys.postBody] as String,
      author: AppStrings.authorName(post[JsonKeys.postUserId] as int),
      publishedAt: DateTime.now(),
      isSynced: true,
    );
  }
}
