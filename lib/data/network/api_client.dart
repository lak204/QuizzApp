import 'package:connectivity_plus/connectivity_plus.dart';
import 'app_exception.dart';

class ApiClient {
  final String baseUrl;
  final Duration timeout;

  ApiClient({
    this.baseUrl = 'https://api.example.com',
    this.timeout = const Duration(seconds: 30),
  });

  // Kiểm tra kết nối internet
  Future<bool> _hasInternetConnection() async {
  final connectivityResult = await Connectivity().checkConnectivity();
  return connectivityResult.contains(ConnectivityResult.none) == false;
  }

  // Mock GET request
  Future<dynamic> get(String endpoint) async {
    if (!await _hasInternetConnection()) {
      throw NetworkException(message: 'No internet connection');
    }

    try {
      await Future.delayed(const Duration(seconds: 1)); // Simulate network delay
      
      // Mock data cho demo
      return _getMockData(endpoint);
    } catch (e) {
      throw ServerException(message: 'Failed to fetch data', error: e);
    }
  }

  // Mock POST request
  Future<dynamic> post(String endpoint, Map<String, dynamic> data) async {
    if (!await _hasInternetConnection()) {
      throw NetworkException(message: 'No internet connection');
    }

    try {
      await Future.delayed(const Duration(seconds: 1));
      
      // Mock response
      return _postMockData(endpoint, data);
    } catch (e) {
      throw ServerException(message: 'Failed to post data', error: e);
    }
  }

  // Mock data responses
  dynamic _getMockData(String endpoint) {
    if (endpoint.contains('/quizzes')) {
      return {
        'data': [
          {
            'id': '1',
            'title': 'Flutter Basics',
            'category': 'Programming',
            'description': 'Test your Flutter knowledge',
            'questions': [
              {
                'id': 'q1',
                'question': 'What is Flutter?',
                'options': [
                  'A mobile framework',
                  'A programming language',
                  'A database',
                  'An IDE'
                ],
                'correctAnswerIndex': 0,
                'explanation': 'Flutter is a mobile framework by Google'
              },
              {
                'id': 'q2',
                'question': 'What language does Flutter use?',
                'options': ['Java', 'Kotlin', 'Dart', 'Swift'],
                'correctAnswerIndex': 2,
                'explanation': 'Flutter uses Dart programming language'
              }
            ],
            'score': 0,
            'isCompleted': false
          },
          {
            'id': '2',
            'title': 'Dart Programming',
            'category': 'Programming',
            'description': 'Learn Dart fundamentals',
            'questions': [
              {
                'id': 'q3',
                'question': 'Is Dart statically typed?',
                'options': ['Yes', 'No', 'Sometimes', 'Unknown'],
                'correctAnswerIndex': 0,
                'explanation': 'Dart is a statically typed language'
              }
            ],
            'score': 0,
            'isCompleted': false
          }
        ]
      };
    }
    
    return {'data': []};
  }

  dynamic _postMockData(String endpoint, Map<String, dynamic> data) {
    if (endpoint.contains('/login')) {
      final email = data['email'] as String?;
      final password = data['password'] as String?;
      
      if (email == 'demo@quiz.com' && password == '123456') {
        return {
          'data': {
            'id': 'user_123',
            'email': email,
            'name': 'Demo User',
            'score': 0,
            'createdAt': DateTime.now().toIso8601String()
          },
          'token': 'mock_token_12345'
        };
      } else {
        throw UnauthorizedException(message: 'Invalid email or password');
      }
    }
    
    if (endpoint.contains('/register')) {
      return {
        'data': {
          'id': 'user_new',
          'email': data['email'],
          'name': data['name'],
          'score': 0,
          'createdAt': DateTime.now().toIso8601String()
        },
        'token': 'mock_token_new'
      };
    }
    
    return {'data': null};
  }
}
