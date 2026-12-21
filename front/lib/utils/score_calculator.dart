import 'dart:math';

class SimulationResult {
  final int task1Score;
  final int task2Score;
  final int totalScore;
  final String verdict;

  const SimulationResult({
    required this.task1Score,
    required this.task2Score,
    required this.totalScore,
    required this.verdict,
  });
}

class ScoreCalculator {
  static SimulationResult calculate({
    required List<String> userSequence,
    required List<String> correctSequence,
    required bool isReportCorrect,
  }) {
    final totalRows = correctSequence.length;
    int pointsPerRow = 0;

    switch (totalRows) {
      case 8:
        pointsPerRow = 10;
        break;
      case 7:
        pointsPerRow = 11;
        break;
      case 6:
        pointsPerRow = 13;
        break;
      case 5:
        pointsPerRow = 15;
        break;
      case 4:
        pointsPerRow = 18;
        break;
      case 3:
        pointsPerRow = 23;
        break;
      default:
        pointsPerRow = totalRows > 0 ? (75 ~/ totalRows) : 0;
    }

    int correctPositions = 0;
    for (int i = 0; i < totalRows && i < userSequence.length; i++) {
      if (userSequence[i] == correctSequence[i]) {
        correctPositions++;
      }
    }

    final int task1Score = correctPositions * pointsPerRow;
    final int remainder = (correctPositions == totalRows) ? (100 - totalRows * pointsPerRow) : 0;
    final int task2Score = isReportCorrect ? min(task1Score, 74) : 0;
    
    final int rawTotal = (correctPositions == totalRows && isReportCorrect)
        ? 100
        : min(100, task1Score + (isReportCorrect ? remainder : 0));

    String verdict;
    if (rawTotal >= 90) {
      verdict = 'Отличное понимание расследования';
    } else if (rawTotal >= 75) {
      verdict = 'Хорошее понимание';
    } else if (rawTotal >= 60) {
      verdict = 'Базовые знания сформированы';
    } else {
      verdict = 'Необходимо повторное изучение материала';
    }

    return SimulationResult(
      task1Score: task1Score,
      task2Score: task2Score,
      totalScore: rawTotal,
      verdict: verdict,
    );
  }
}
