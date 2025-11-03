import 'package:simple_quiz_app/models/quiz.dart';
import 'package:simple_quiz_app/models/question.dart';
import 'package:simple_quiz_app/repository/quiz_repository.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

/// Service để tạo quiz mẫu ban đầu cho người dùng
class QuizSeedService {
  final QuizRepository _repository;
  static const String _seedDataKey = 'quiz_seed_data_initialized';

  QuizSeedService(this._repository);

  /// Kiểm tra và khởi tạo quiz mẫu nếu chưa có
  Future<void> initializeSeedData() async {
    final prefs = await SharedPreferences.getInstance();
    final isInitialized = prefs.getBool(_seedDataKey) ?? false;

    if (!isInitialized) {
      if (kDebugMode) {
        print('📚 Initializing seed quizzes...');
      }
      
      await _createSeedQuizzes();
      await prefs.setBool(_seedDataKey, true);
      
      if (kDebugMode) {
        print('✅ Seed quizzes initialized successfully');
      }
    }
  }

  /// Tạo các quiz mẫu
  Future<void> _createSeedQuizzes() async {
    // Quiz 1: General Knowledge
    await _createGeneralKnowledgeQuiz();
    
    // Quiz 2: Science & Technology
    await _createScienceTechQuiz();
    
    // Quiz 3: History & Culture
    await _createHistoryCultureQuiz();
    
    // Quiz 4: Geography
    await _createGeographyQuiz();
    
    // Quiz 5: Sports & Entertainment
    await _createSportsEntertainmentQuiz();
  }

  Future<void> _createGeneralKnowledgeQuiz() async {
    final quiz = Quiz(
      title: '🌍 Kiến Thức Tổng Hợp',
      description: 'Các câu hỏi về kiến thức phổ thông dành cho mọi người',
      category: 'General Knowledge',
      difficulty: 'Easy',
      importedAt: DateTime.now(),
      questionCount: 10,
      creatorId: null, // null = quiz hệ thống
      isPublic: true,
      tags: ['kiến thức tổng hợp', 'cơ bản', 'phổ thông'],
    );

    final questions = [
      const Question(
        questionText: 'Thủ đô của Việt Nam là gì?',
        optionA: 'Hà Nội',
        optionB: 'Thành phố Hồ Chí Minh',
        optionC: 'Đà Nẵng',
        optionD: 'Huế',
        correctAnswer: 'A',
      ),
      const Question(
        questionText: 'Có bao nhiêu châu lục trên Trái Đất?',
        optionA: '5',
        optionB: '6',
        optionC: '7',
        optionD: '8',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Màu sắc nào không có trong cờ Việt Nam?',
        optionA: 'Đỏ',
        optionB: 'Vàng',
        optionC: 'Xanh',
        optionD: 'Trắng',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Đại dương lớn nhất thế giới là gì?',
        optionA: 'Đại Tây Dương',
        optionB: 'Ấn Độ Dương',
        optionC: 'Thái Bình Dương',
        optionD: 'Bắc Băng Dương',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Ngày Quốc khánh Việt Nam là ngày nào?',
        optionA: '30/4',
        optionB: '2/9',
        optionC: '1/5',
        optionD: '19/5',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Hành tinh nào gần Mặt Trời nhất?',
        optionA: 'Sao Kim',
        optionB: 'Sao Thủy',
        optionC: 'Trái Đất',
        optionD: 'Sao Hỏa',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Nước nào có dân số đông nhất thế giới (2024)?',
        optionA: 'Trung Quốc',
        optionB: 'Ấn Độ',
        optionC: 'Mỹ',
        optionD: 'Indonesia',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Olympic 2024 được tổ chức tại đâu?',
        optionA: 'Tokyo, Nhật Bản',
        optionB: 'Paris, Pháp',
        optionC: 'London, Anh',
        optionD: 'Los Angeles, Mỹ',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Loài động vật nào là biểu tượng của WWF?',
        optionA: 'Hổ',
        optionB: 'Gấu trúc',
        optionC: 'Voi',
        optionD: 'Tê giác',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Đơn vị tiền tệ của Nhật Bản là gì?',
        optionA: 'Won',
        optionB: 'Yuan',
        optionC: 'Yen',
        optionD: 'Rupee',
        correctAnswer: 'C',
      ),
    ];

    await _repository.saveQuiz(quiz, questions);
  }

  Future<void> _createScienceTechQuiz() async {
    final quiz = Quiz(
      title: '🔬 Khoa Học & Công Nghệ',
      description: 'Kiểm tra kiến thức về khoa học và công nghệ hiện đại',
      category: 'Science & Technology',
      difficulty: 'Medium',
      importedAt: DateTime.now(),
      questionCount: 10,
      creatorId: null,
      isPublic: true,
      tags: ['khoa học', 'công nghệ', 'lập trình', 'AI'],
    );

    final questions = [
      const Question(
        questionText: 'AI là viết tắt của từ gì?',
        optionA: 'Automated Intelligence',
        optionB: 'Artificial Intelligence',
        optionC: 'Advanced Internet',
        optionD: 'Analog Interface',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Người sáng lập Apple là ai?',
        optionA: 'Bill Gates',
        optionB: 'Elon Musk',
        optionC: 'Steve Jobs',
        optionD: 'Mark Zuckerberg',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'DNA có nghĩa là gì?',
        optionA: 'Digital Network Access',
        optionB: 'Deoxyribonucleic Acid',
        optionC: 'Dynamic Neural Algorithm',
        optionD: 'Data Network Analysis',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Ngôn ngữ lập trình nào được sử dụng nhiều nhất cho phát triển web?',
        optionA: 'Python',
        optionB: 'Java',
        optionC: 'JavaScript',
        optionD: 'C++',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Tốc độ ánh sáng trong chân không là bao nhiêu?',
        optionA: '299,792 km/s',
        optionB: '199,792 km/s',
        optionC: '399,792 km/s',
        optionD: '99,792 km/s',
        correctAnswer: 'A',
      ),
      const Question(
        questionText: 'Google được thành lập năm nào?',
        optionA: '1996',
        optionB: '1998',
        optionC: '2000',
        optionD: '2002',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Hệ điều hành Android được phát triển bởi công ty nào?',
        optionA: 'Apple',
        optionB: 'Microsoft',
        optionC: 'Google',
        optionD: 'Samsung',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Công thức hóa học của nước là gì?',
        optionA: 'H2O',
        optionB: 'CO2',
        optionC: 'O2',
        optionD: 'H2O2',
        correctAnswer: 'A',
      ),
      const Question(
        questionText: 'CPU là viết tắt của từ gì?',
        optionA: 'Computer Processing Unit',
        optionB: 'Central Processing Unit',
        optionC: 'Core Processing Unit',
        optionD: 'Central Program Unit',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Tesla được thành lập bởi ai?',
        optionA: 'Elon Musk (người sáng lập)',
        optionB: 'Elon Musk (đầu tư và lãnh đạo)',
        optionC: 'Martin Eberhard và Marc Tarpenning',
        optionD: 'Jeff Bezos',
        correctAnswer: 'C',
      ),
    ];

    await _repository.saveQuiz(quiz, questions);
  }

  Future<void> _createHistoryCultureQuiz() async {
    final quiz = Quiz(
      title: '🏛️ Lịch Sử & Văn Hóa',
      description: 'Khám phá kiến thức về lịch sử và văn hóa thế giới',
      category: 'History & Culture',
      difficulty: 'Medium',
      importedAt: DateTime.now(),
      questionCount: 8,
      creatorId: null,
      isPublic: true,
      tags: ['lịch sử', 'văn hóa', 'nghệ thuật'],
    );

    final questions = [
      const Question(
        questionText: 'Chiến tranh thế giới thứ 2 kết thúc năm nào?',
        optionA: '1943',
        optionB: '1944',
        optionC: '1945',
        optionD: '1946',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Kim tự tháp Giza nằm ở đâu?',
        optionA: 'Ai Cập',
        optionB: 'Mexico',
        optionC: 'Peru',
        optionD: 'Ấn Độ',
        correctAnswer: 'A',
      ),
      const Question(
        questionText: 'Họa sĩ vẽ bức "Mona Lisa" là ai?',
        optionA: 'Van Gogh',
        optionB: 'Picasso',
        optionC: 'Leonardo da Vinci',
        optionD: 'Michelangelo',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Bức tường Vạn Lý Trường Thành ở nước nào?',
        optionA: 'Nhật Bản',
        optionB: 'Trung Quốc',
        optionC: 'Hàn Quốc',
        optionD: 'Mông Cổ',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Cuộc Cách mạng Tháng Tám ở Việt Nam diễn ra năm nào?',
        optionA: '1944',
        optionB: '1945',
        optionC: '1946',
        optionD: '1954',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Shakespeare là người nước nào?',
        optionA: 'Pháp',
        optionB: 'Đức',
        optionC: 'Anh',
        optionD: 'Ý',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Người đầu tiên đặt chân lên Mặt Trăng là ai?',
        optionA: 'Yuri Gagarin',
        optionB: 'Neil Armstrong',
        optionC: 'Buzz Aldrin',
        optionD: 'John Glenn',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Đế chế La Mã sụp đổ vào thế kỷ nào?',
        optionA: 'Thế kỷ 3',
        optionB: 'Thế kỷ 4',
        optionC: 'Thế kỷ 5',
        optionD: 'Thế kỷ 6',
        correctAnswer: 'C',
      ),
    ];

    await _repository.saveQuiz(quiz, questions);
  }

  Future<void> _createGeographyQuiz() async {
    final quiz = Quiz(
      title: '🗺️ Địa Lý Thế Giới',
      description: 'Thử thách kiến thức địa lý của bạn',
      category: 'Geography',
      difficulty: 'Easy',
      importedAt: DateTime.now(),
      questionCount: 8,
      creatorId: null,
      isPublic: true,
      tags: ['địa lý', 'thế giới', 'du lịch'],
    );

    final questions = [
      const Question(
        questionText: 'Quốc gia nào có diện tích lớn nhất thế giới?',
        optionA: 'Canada',
        optionB: 'Trung Quốc',
        optionC: 'Mỹ',
        optionD: 'Nga',
        correctAnswer: 'D',
      ),
      const Question(
        questionText: 'Núi cao nhất thế giới là gì?',
        optionA: 'K2',
        optionB: 'Mount Everest',
        optionC: 'Kilimanjaro',
        optionD: 'Mont Blanc',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Sông dài nhất thế giới là gì?',
        optionA: 'Sông Nile',
        optionB: 'Sông Amazon',
        optionC: 'Sông Yangtze',
        optionD: 'Sông Mississippi',
        correctAnswer: 'A',
      ),
      const Question(
        questionText: 'Quốc gia nào có nhiều đảo nhất?',
        optionA: 'Indonesia',
        optionB: 'Philippines',
        optionC: 'Thụy Điển',
        optionD: 'Nhật Bản',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Sa mạc lớn nhất thế giới là gì?',
        optionA: 'Sa mạc Sahara',
        optionB: 'Sa mạc Gobi',
        optionC: 'Sa mạc Arabian',
        optionD: 'Sa mạc Antarctica',
        correctAnswer: 'D',
      ),
      const Question(
        questionText: 'Thủ đô của Australia là gì?',
        optionA: 'Sydney',
        optionB: 'Melbourne',
        optionC: 'Canberra',
        optionD: 'Brisbane',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Biển nào mặn nhất thế giới?',
        optionA: 'Biển Đen',
        optionB: 'Biển Chết',
        optionC: 'Biển Đỏ',
        optionD: 'Biển Baltic',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Quốc gia nào được gọi là "Xứ sở Hoa Anh Đào"?',
        optionA: 'Trung Quốc',
        optionB: 'Hàn Quốc',
        optionC: 'Nhật Bản',
        optionD: 'Thái Lan',
        correctAnswer: 'C',
      ),
    ];

    await _repository.saveQuiz(quiz, questions);
  }

  Future<void> _createSportsEntertainmentQuiz() async {
    final quiz = Quiz(
      title: '⚽ Thể Thao & Giải Trí',
      description: 'Kiến thức về thể thao và giải trí',
      category: 'Sports & Entertainment',
      difficulty: 'Easy',
      importedAt: DateTime.now(),
      questionCount: 8,
      creatorId: null,
      isPublic: true,
      tags: ['thể thao', 'giải trí', 'bóng đá', 'điện ảnh'],
    );

    final questions = [
      const Question(
        questionText: 'World Cup 2022 được tổ chức tại đâu?',
        optionA: 'Russia',
        optionB: 'Qatar',
        optionC: 'Brazil',
        optionD: 'Đức',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Có bao nhiêu cầu thủ trong một đội bóng đá?',
        optionA: '10',
        optionB: '11',
        optionC: '12',
        optionD: '13',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'Oscar là giải thưởng của lĩnh vực nào?',
        optionA: 'Âm nhạc',
        optionB: 'Văn học',
        optionC: 'Điện ảnh',
        optionD: 'Thể thao',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Lionel Messi đến từ quốc gia nào?',
        optionA: 'Brazil',
        optionB: 'Argentina',
        optionC: 'Uruguay',
        optionD: 'Tây Ban Nha',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'NBA là giải đấu của môn thể thao nào?',
        optionA: 'Bóng rổ',
        optionB: 'Bóng đá',
        optionC: 'Bóng chày',
        optionD: 'Khúc côn cầu',
        correctAnswer: 'A',
      ),
      const Question(
        questionText: 'Phim "Titanic" ra mắt năm nào?',
        optionA: '1995',
        optionB: '1996',
        optionC: '1997',
        optionD: '1998',
        correctAnswer: 'C',
      ),
      const Question(
        questionText: 'Usain Bolt là vận động viên của môn thể thao nào?',
        optionA: 'Bơi lội',
        optionB: 'Điền kinh',
        optionC: 'Đua xe',
        optionD: 'Boxing',
        correctAnswer: 'B',
      ),
      const Question(
        questionText: 'BTS là nhóm nhạc đến từ quốc gia nào?',
        optionA: 'Nhật Bản',
        optionB: 'Trung Quốc',
        optionC: 'Hàn Quốc',
        optionD: 'Thái Lan',
        correctAnswer: 'C',
      ),
    ];

    await _repository.saveQuiz(quiz, questions);
  }

  /// Reset seed data (for testing)
  Future<void> resetSeedData() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_seedDataKey);
  }
}

