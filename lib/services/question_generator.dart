import 'dart:math';
import '../models/game_mode.dart';
import '../models/game_question.dart';

class QuestionGenerator {
  static final Random _random = Random();

  static List<GameQuestion> generateQuestions(GameType type, Difficulty difficulty, {int count = 10}) {
    List<GameQuestion> questions = [];
    for (int i = 0; i < count; i++) {
      switch (type) {
        case GameType.math:
          questions.add(_generateMathQuestion(difficulty));
          break;
        case GameType.pattern:
          questions.add(_generatePatternQuestion(difficulty));
          break;
        case GameType.memory:
          questions.add(_generateMemoryQuestion(difficulty));
          break;
        case GameType.logic:
          questions.add(_generateLogicQuestion(difficulty, i));
          break;
      }
    }
    return questions;
  }

  // --- MATH CHALLENGE ---
  static GameQuestion _generateMathQuestion(Difficulty difficulty) {
    int num1 = 0;
    int num2 = 0;
    String op = '+';
    int answer = 0;

    int maxVal = difficulty == Difficulty.easy ? 20 : (difficulty == Difficulty.medium ? 50 : 100);
    List<String> ops = difficulty == Difficulty.easy
        ? ['+', '-']
        : (difficulty == Difficulty.medium ? ['+', '-', '*'] : ['+', '-', '*', '/']);

    op = ops[_random.nextInt(ops.length)];

    if (op == '+') {
      num1 = _random.nextInt(maxVal) + 1;
      num2 = _random.nextInt(maxVal) + 1;
      answer = num1 + num2;
    } else if (op == '-') {
      num1 = _random.nextInt(maxVal) + 10;
      num2 = _random.nextInt(num1) + 1;
      answer = num1 - num2;
    } else if (op == '*') {
      num1 = _random.nextInt(difficulty == Difficulty.medium ? 12 : 20) + 2;
      num2 = _random.nextInt(10) + 2;
      answer = num1 * num2;
    } else if (op == '/') {
      num2 = _random.nextInt(10) + 2;
      answer = _random.nextInt(12) + 2;
      num1 = num2 * answer;
    }

    String prompt = '$num1 $op $num2 = ?';
    List<int> options = _generateDistractors(answer, 4, 15);
    options.shuffle();

    return GameQuestion(
      prompt: prompt,
      options: options.map((e) => e.toString()).toList(),
      correctIndex: options.indexOf(answer),
    );
  }

  // --- PATTERN CHALLENGE ---
  static GameQuestion _generatePatternQuestion(Difficulty difficulty) {
    int start = _random.nextInt(10) + 1;
    int step = _random.nextInt(5) + 2;
    List<int> sequence = [];
    int nextVal = 0;

    int patternType = _random.nextInt(difficulty == Difficulty.easy ? 2 : 3);

    if (patternType == 0) { // Arithmetic (+step)
      for (int i = 0; i < 4; i++) {
        sequence.add(start + (i * step));
      }
      nextVal = start + (4 * step);
    } else if (patternType == 1) { // Geometric (*2 or *3)
      int mult = difficulty == Difficulty.easy ? 2 : 3;
      int curr = _random.nextInt(5) + 1;
      for (int i = 0; i < 4; i++) {
        sequence.add(curr);
        curr *= mult;
      }
      nextVal = curr;
    } else { // Squares or Alternating
      int curr = _random.nextInt(4) + 1;
      for (int i = 0; i < 4; i++) {
        sequence.add((curr + i) * (curr + i));
      }
      nextVal = (curr + 4) * (curr + 4);
    }

    String prompt = '${sequence.join(", ")}, ?';
    List<int> options = _generateDistractors(nextVal, 4, 10);
    options.shuffle();

    return GameQuestion(
      prompt: prompt,
      options: options.map((e) => e.toString()).toList(),
      correctIndex: options.indexOf(nextVal),
    );
  }

  // --- MEMORY CHALLENGE ---
  static GameQuestion _generateMemoryQuestion(Difficulty difficulty) {
    int length = difficulty == Difficulty.easy ? 4 : (difficulty == Difficulty.medium ? 5 : 6);
    List<int> digits = List.generate(length, (_) => _random.nextInt(9) + 1);
    String targetSeq = digits.join(' - ');

    List<String> options = [targetSeq];
    while (options.length < 4) {
      List<int> fakeDigits = List.from(digits);
      int changeIdx = _random.nextInt(length);
      fakeDigits[changeIdx] = (_random.nextInt(9) + 1);
      String fakeSeq = fakeDigits.join(' - ');
      if (!options.contains(fakeSeq)) {
        options.add(fakeSeq);
      }
    }
    options.shuffle();

    return GameQuestion(
      prompt: 'Select the sequence you just saw:',
      memoryPreview: targetSeq,
      options: options,
      correctIndex: options.indexOf(targetSeq),
    );
  }

  // --- LOGIC CHALLENGE ---
  static GameQuestion _generateLogicQuestion(Difficulty difficulty, int index) {
    final List<Map<String, dynamic>> easyQuestions = [
      {
        'q': 'If a red house is made of red bricks, and a blue house is made of blue bricks, what is a greenhouse made of?',
        'o': ['Green Bricks', 'Glass', 'Wood', 'Plastic'],
        'a': 1
      },
      {
        'q': 'Which word does NOT belong with the others?',
        'o': ['Apple', 'Banana', 'Carrot', 'Grape'],
        'a': 2
      },
      {
        'q': 'Some months have 30 days, some have 31. How many have 28?',
        'o': ['1', '6', '12', '2'],
        'a': 2
      },
      {
        'q': 'If Tom is taller than Dick, and Dick is taller than Harry, who is the shortest?',
        'o': ['Tom', 'Dick', 'Harry', 'Equal height'],
        'a': 2
      },
      {
        'q': 'A doctor gives you 3 pills and tells you to take one every 30 minutes. How long do they last?',
        'o': ['90 mins', '60 mins', '30 mins', '120 mins'],
        'a': 1
      },
      {
        'q': 'Which number is missing: 3, 5, 7, 9, ?',
        'o': ['10', '11', '12', '13'],
        'a': 1
      },
      {
        'q': 'If yesterday was Tuesday, what day is tomorrow?',
        'o': ['Thursday', 'Wednesday', 'Friday', 'Saturday'],
        'a': 0
      },
      {
        'q': 'What gets wetter as it dries?',
        'o': ['Sponge', 'Towel', 'Water', 'Cloud'],
        'a': 1
      },
      {
        'q': 'If you overtake the person in 2nd place in a race, what place are you in?',
        'o': ['1st', '2nd', '3rd', 'Last'],
        'a': 1
      },
      {
        'q': 'Which is heavier: 1 kg of feathers or 1 kg of steel?',
        'o': ['Feathers', 'Steel', 'They weigh the same', 'Depends on gravity'],
        'a': 2
      },
    ];

    final List<Map<String, dynamic>> mediumQuestions = [
      {
        'q': 'A father is twice as old as his son. 10 years ago he was 3 times as old. How old is the son now?',
        'o': ['15', '20', '25', '30'],
        'a': 1
      },
      {
        'q': 'Look at this series: 7, 10, 8, 11, 9, 12, ... What number comes next?',
        'o': ['7', '10', '12', '13'],
        'a': 1
      },
      {
        'q': 'Scylla is older than Charybdis. Hydra is older than Scylla. Is Charybdis older than Hydra?',
        'o': ['Yes', 'No', 'Uncertain', 'Same age'],
        'a': 1
      },
      {
        'q': 'If ALL Cats are Animals, and ALL Animals are Living Things, then ALL Cats are Living Things.',
        'o': ['True', 'False', 'Uncertain', 'None'],
        'a': 0
      },
      {
        'q': 'Which shape has 8 sides?',
        'o': ['Hexagon', 'Heptagon', 'Octagon', 'Nonagon'],
        'a': 2
      },
      {
        'q': 'If 5 cats catch 5 mice in 5 minutes, how many cats are needed to catch 100 mice in 100 minutes?',
        'o': ['100', '20', '5', '1'],
        'a': 2
      },
      {
        'q': 'Select the odd one out: 27, 64, 125, 144',
        'o': ['27', '64', '125', '144'],
        'a': 3
      },
      {
        'q': 'If South-East becomes North, what does West become?',
        'o': ['North-East', 'South-East', 'South-West', 'North-West'],
        'a': 1
      },
      {
        'q': 'A farmer has 17 sheep. All but 9 die. How many are left?',
        'o': ['8', '9', '0', '17'],
        'a': 1
      },
      {
        'q': 'Which fraction is the largest?',
        'o': ['3/4', '7/9', '4/5', '5/7'],
        'a': 2
      },
    ];

    var pool = difficulty == Difficulty.easy ? easyQuestions : mediumQuestions;
    var item = pool[index % pool.length];

    return GameQuestion(
      prompt: item['q'] as String,
      options: List<String>.from(item['o'] as List),
      correctIndex: item['a'] as int,
    );
  }

  static List<int> _generateDistractors(int correct, int count, int range) {
    Set<int> results = {correct};
    while (results.length < count) {
      int offset = (_random.nextInt(range) + 1) * (_random.nextBool() ? 1 : -1);
      int val = correct + offset;
      if (val >= 0 && val != correct) {
        results.add(val);
      }
    }
    return results.toList();
  }
}