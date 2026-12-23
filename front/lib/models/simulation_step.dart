class AnswerOption {
  final String text;
  final bool isCorrect;
  final String explanation;

  const AnswerOption({
    required this.text,
    required this.isCorrect,
    required this.explanation,
  });
}

class SimulationStep {
  final String stepTitle;
  final String situation;
  final String logSnippet;
  final String question;
  final List<AnswerOption> options;

  const SimulationStep({
    required this.stepTitle,
    required this.situation,
    required this.logSnippet,
    required this.question,
    required this.options,
  });
}
