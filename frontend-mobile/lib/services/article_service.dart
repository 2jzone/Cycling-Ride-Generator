import '../constants.dart';
import '../models/article_model.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class ArticleService {
  List listData = [];
  Map mapData = {};

  // GET - Fetch all articles
  Future<List> getAllArticle() async {
    try {
      // Debug: Print the HOST and full URL
      print('🔍 DEBUG: HOST = $host');
      print('🔍 DEBUG: Full URL = $host/api/articles');
      
      http.Response response = await http.get(
        Uri.parse('$host/api/articles'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      print('🔍 DEBUG: Status Code = ${response.statusCode}');
      print('🔍 DEBUG: Response Body Length = ${response.body.length} characters');
      print('🔍 DEBUG: First 200 chars = ${response.body.substring(0, response.body.length > 200 ? 200 : response.body.length)}');

      if (response.statusCode == 200) {
        final decoded = jsonDecode(response.body);
        print('🔍 DEBUG: Decoded data type = ${decoded.runtimeType}');
        
        // Handle both cases: direct array or wrapped in object
        if (decoded is List) {
          // Response is a direct array
          listData = decoded;
          print('✅ Response is a List with ${listData.length} items');
        } else if (decoded is Map) {
          // Response is an object, try to find the array inside
          print('🔍 Response is a Map with keys: ${decoded.keys.toList()}');
          
          // Try common key names
          if (decoded.containsKey('data')) {
            listData = decoded['data'] as List;
            print('✅ Found array in "data" key with ${listData.length} items');
          } else if (decoded.containsKey('articles')) {
            listData = decoded['articles'] as List;
            print('✅ Found array in "articles" key with ${listData.length} items');
          } else if (decoded.containsKey('results')) {
            listData = decoded['results'] as List;
            print('✅ Found array in "results" key with ${listData.length} items');
          } else {
            // If no common key found, get the first value that's a list
            final firstListValue = decoded.values.firstWhere(
              (value) => value is List,
              orElse: () => [],
            );
            if (firstListValue is List && firstListValue.isNotEmpty) {
              listData = firstListValue;
              print('✅ Found array in first list value with ${listData.length} items');
            } else {
              throw Exception('Response is a Map but contains no array of articles. Keys: ${decoded.keys.toList()}');
            }
          }
        } else {
          throw Exception('Unexpected response type: ${decoded.runtimeType}');
        }
        
        if (listData.isNotEmpty) {
          print('🔍 DEBUG: First item = ${listData.first}');
        }
        return listData;
      } else {
        throw Exception('Failed to load data: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      print('❌ ERROR in getAllArticle: $e');
      rethrow;
    }
  }

  // POST - Create new article
  Future<Map> createArticle(dynamic article) async {
    try {
      final response = await http.post(
        Uri.parse('$host/api/articles'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(article),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        mapData = jsonDecode(response.body);
        return mapData;
      } else {
        throw Exception(
          'Failed to create article: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error creating article: $e');
    }
  }

  // PUT - Update existing article
  Future<Map> updateArticle(String id, dynamic article) async {
    try {
      final response = await http.put(
        Uri.parse('$host/api/articles/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
        body: jsonEncode(article),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        mapData = jsonDecode(response.body);
        return mapData;
      } else {
        throw Exception(
          'Failed to update article: ${response.statusCode} ${response.body}',
        );
      }
    } catch (e) {
      throw Exception('Error updating article: $e');
    }
  }

  // DELETE - Delete article
  Future<void> deleteArticle(String id) async {
    try {
      final response = await http.delete(
        Uri.parse('$host/api/articles/$id'),
        headers: {
          'Content-Type': 'application/json',
          'Accept': 'application/json',
        },
      );

      if (response.statusCode != 200 && response.statusCode != 204) {
        throw Exception('Failed to delete article: ${response.statusCode}');
      }
    } catch (e) {
      throw Exception('Error deleting article: $e');
    }
  }
}