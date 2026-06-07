import 'dart:math';
import '../../domain/entities/module_type.dart';
import '../../domain/entities/question.dart';
import '../../domain/entities/user_progress.dart';

class QuestionGenerator {
  static final _random = Random();

  static List<Question> generateQuestions(ModuleType module, int level) {
    switch (module) {
      case ModuleType.math:
        return _generateMathQuestions(level);
      case ModuleType.geometry:
        return _generateGeometryQuestions(level);
      case ModuleType.iq:
        return _generateIQQuestions(level);
      case ModuleType.matching:
        return _generateMatchingQuestions(level);
      case ModuleType.guessing:
        return _generateGuessingQuestions(level);
      default:
        return _generateMathQuestions(level); // Fallback
    }
  }

  static List<Question> _generateMatchingQuestions(int level) {
    List<Question> questions = [];
    
    int pairCount = 5;
    if (level <= 10) {
      pairCount = 5;
    } else if (level <= 40) {
      pairCount = 10;
    } else {
      pairCount = 20;
    }

    final shapes = [
      'assets/images/shapes/simple/circle.png',
      'assets/images/shapes/simple/square.png',
      'assets/images/shapes/simple/triangle.png',
      'assets/images/shapes/simple/rectangle.png',
      'assets/images/shapes/simple/ellipce.png',
      'assets/images/shapes/simple/kite_shape.png',
      'assets/images/shapes/simple/parallelogram.png',
      'assets/images/shapes/simple/rombus.png',
      'assets/images/shapes/intermediate/cloud.png',
      'assets/images/shapes/intermediate/crescent.png',
      'assets/images/shapes/intermediate/five_pointed_star.png',
      'assets/images/shapes/intermediate/heart_shape.png',
      'assets/images/shapes/intermediate/semi_circle.png',
      'assets/images/shapes/intermediate/arch_down.png',
      'assets/images/shapes/intermediate/arch_up.png',
      'assets/images/shapes/intermediate/foru_pointed_star.png',
      'assets/images/shapes/very simple/arrow_down.png',
      'assets/images/shapes/very simple/arrow_left.png',
      'assets/images/shapes/very simple/arrow_right.png',
      'assets/images/shapes/very simple/arrow_up.png',
    ];

    for (int i = 0; i < 5; i++) {
      shapes.shuffle();
      // Ensure we don't take more than available if shapes list is small, 
      // but here we have 20 shapes and max pairCount is 20.
      final selected = shapes.take(min(pairCount, shapes.length)).toList();
      
      List<String> pairs = [];
      for (var s in selected) {
        pairs.add(s);
        pairs.add(s);
      }
      pairs.shuffle();

      questions.add(Question(
        id: 'match_${level}_${_random.nextInt(1000)}',
        question: pairs.join('|'),
        options: const [],
        correctAnswer: selected.join('|'),
      ));
    }

    return questions;
  }

  static List<Question> _generateGuessingQuestions(int level) {
    List<Question> questions = [];
    
    // Expanded pool for guessing to avoid repetition
    final animals = [
      {'name': 'Elephant', 'hint': 'I have a long trunk and big ears'},
      {'name': 'Lion', 'hint': 'I have a big mane and I roar'},
      {'name': 'Giraffe', 'hint': 'I have a very long neck to eat leaves'},
      {'name': 'Monkey', 'hint': 'I love to swing on trees and eat bananas'},
      {'name': 'Rabbit', 'hint': 'I have long ears and love carrots'},
      {'name': 'Snake', 'hint': 'I slither on the ground and hiss'},
      {'name': 'Bird', 'hint': 'I have wings and I can fly high'},
      {'name': 'Frog', 'hint': 'I am green and I love to jump'},
      {'name': 'Bee', 'hint': 'I make honey and say Bzzz'},
      {'name': 'Cow', 'hint': 'I give milk and say Moo'},
    ];

    animals.shuffle();
    final roundAnimals = animals.take(5).toList();

    for (var animal in roundAnimals) {
      final correctName = animal['name']!;
      
      Set<String> options = {correctName};
      while (options.length < 4) {
        options.add(animals[_random.nextInt(animals.length)]['name']!);
      }
      List<String> optionsList = options.toList();
      optionsList.shuffle();

      questions.add(Question(
        id: 'guess_${level}_${_random.nextInt(1000)}',
        question: animal['hint']!,
        options: optionsList,
        correctAnswer: correctName,
      ));
    }

    return questions;
  }

  static List<Question> _generateMathQuestions(int level) {
    List<Question> questions = [];
    int maxNumber = 10;
    int count = 10;

    if (level <= 10) {
      maxNumber = 10; // Beginner
    } else if (level <= 40) {
      maxNumber = 50; // Intermediate
    } else {
      maxNumber = 100; // Advanced
    }

    for (int i = 0; i < count; i++) {
      int a = _random.nextInt(maxNumber) + 1;
      int b = _random.nextInt(maxNumber) + 1;
      
      // Determine operation based on level
      String op = '+';
      if (level > 5 && _random.nextBool()) op = '-';
      if (level > 20 && _random.nextDouble() > 0.7) op = '×';
      
      int result;
      if (op == '+') {
        result = a + b;
      } else if (op == '-') {
        // Ensure non-negative result for kids
        if (a < b) {
          int temp = a;
          a = b;
          b = temp;
        }
        result = a - b;
      } else {
        // Multiplication - keep b small for sanity
        b = _random.nextInt(10) + 1;
        result = a * b;
      }

      String qText = '$a $op $b = ?';
      List<String> options = _generateOptions(result, maxNumber * 2);

      questions.add(Question(
        id: 'math_${level}_$i',
        question: qText,
        options: options,
        correctAnswer: result.toString(),
      ));
    }
    return questions;
  }

  static List<Question> _generateGeometryQuestions(int level) {
    List<Question> questions = [];

    // Define shape sets based on folder structure
    final verySimple = [
      {'name': 'Arrow Down', 'path': 'assets/images/shapes/very simple/arrow_down.png'},
      {'name': 'Arrow Left', 'path': 'assets/images/shapes/very simple/arrow_left.png'},
      {'name': 'Arrow Right', 'path': 'assets/images/shapes/very simple/arrow_right.png'},
      {'name': 'Arrow Up', 'path': 'assets/images/shapes/very simple/arrow_up.png'},
    ];

    final simple = [
      {'name': 'Circle', 'path': 'assets/images/shapes/simple/circle.png'},
      {'name': 'Ellipse', 'path': 'assets/images/shapes/simple/ellipce.png'},
      {'name': 'Kite', 'path': 'assets/images/shapes/simple/kite_shape.png'},
      {'name': 'Parallelogram', 'path': 'assets/images/shapes/simple/parallelogram.png'},
      {'name': 'Rectangle', 'path': 'assets/images/shapes/simple/rectangle.png'},
      {'name': 'Rombus', 'path': 'assets/images/shapes/simple/rombus.png'},
      {'name': 'Square', 'path': 'assets/images/shapes/simple/square.png'},
      {'name': 'Triangle', 'path': 'assets/images/shapes/simple/triangle.png'},
    ];

    final polygon = [
      {'name': 'Decagon', 'path': 'assets/images/shapes/simple/Polygon/decagon.png'},
      {'name': 'Hexagon', 'path': 'assets/images/shapes/simple/Polygon/hexagon.png'},
      {'name': 'Octagon', 'path': 'assets/images/shapes/simple/Polygon/octagon.png'},
      {'name': 'Pentagon', 'path': 'assets/images/shapes/simple/Polygon/pentagon.png'},
    ];

    final intermediate = [
      {'name': 'Cloud', 'path': 'assets/images/shapes/intermediate/cloud.png'},
      {'name': 'Crescent', 'path': 'assets/images/shapes/intermediate/crescent.png'},
      {'name': 'Star', 'path': 'assets/images/shapes/intermediate/five_pointed_star.png'},
      {'name': 'Heart', 'path': 'assets/images/shapes/intermediate/heart_shape.png'},
      {'name': 'Semi Circle', 'path': 'assets/images/shapes/intermediate/semi_circle.png'},
    ];

    final advance = [
      {'name': 'Cone', 'path': 'assets/images/shapes/advance/cone.png'},
      {'name': 'Cube', 'path': 'assets/images/shapes/advance/cube.png'},
      {'name': 'Cylinder', 'path': 'assets/images/shapes/advance/cylinder.png'},
      {'name': 'Pyramid', 'path': 'assets/images/shapes/advance/pyramid.png'},
    ];

    List<Map<String, String>> pool = [];
    if (level <= 5) {
      pool = [...verySimple, ...simple];
    } else if (level <= 10) {
      pool = [...simple];
    } else if (level <= 25) {
      pool = [...simple, ...polygon];
    } else if (level <= 40) {
      pool = [...polygon, ...intermediate];
    } else if (level <= 65) {
      pool = [...intermediate, ...advance];
    } else {
      pool = [...advance];
    }

    for (int i = 0; i < 10; i++) {
      final correctItem = pool[_random.nextInt(pool.length)];
      final correctName = correctItem['name']!;
      final imagePath = correctItem['path']!;

      Set<String> options = {correctName};
      while (options.length < 4) {
        options.add(pool[_random.nextInt(pool.length)]['name']!);
      }
      List<String> optionsList = options.toList();
      optionsList.shuffle();

      questions.add(Question(
        id: 'geom_$level\_$i',
        question: 'What shape is this?',
        options: optionsList,
        correctAnswer: correctName,
        imageUrl: imagePath,
      ));
    }
    return questions;
  }


  static List<Question> _generateIQQuestions(int level) {
    // Sequence pattern logic: 2, 4, 6, ?
    List<Question> questions = [];
    for (int i = 0; i < 10; i++) {
      int start = _random.nextInt(10);
      int step = _random.nextInt(5) + 1;
      int a = start;
      int b = start + step;
      int c = start + step * 2;
      int result = start + step * 3;

      List<String> options = _generateOptions(result, result + 10);

      questions.add(Question(
        id: 'iq_${level}_$i',
        question: '$a, $b, $c, ... What comes next?',
        options: options,
        correctAnswer: result.toString(),
      ));
    }
    return questions;
  }

  static List<String> _generateOptions(int correct, int max) {
    Set<int> options = {correct};
    while (options.length < 4) {
      int offset = _random.nextInt(10) + 1;
      int val = _random.nextBool() ? correct + offset : correct - offset;
      if (val >= 0) options.add(val);
    }
    List<String> list = options.map((e) => e.toString()).toList();
    list.shuffle();
    return list;
  }
}
