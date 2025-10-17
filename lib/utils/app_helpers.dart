class AppHelpers {
  static double calculatePercentage(int score, int total) {
    if (total == 0) return 0;
    return (score / total) * 100;
  }

  static String formatScore(int score, int total) => '\$score / $total';

  static String formatPercentage(double percentage) => '${percentage.toStringAsFixed(0)}%';
}
