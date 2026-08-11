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
      case ModuleType.puzzle:
        return _generatePuzzleQuestions(level);
      default:
        return _generateMathQuestions(level); // Fallback
    }
  }

  static List<Question> _generatePuzzleQuestions(int level) {
    List<Question> questions = [];
    String gridSize; // "rows,cols"
    String selectedImage;

    // Determine difficulty, grid size, and asset path based on level
    if (level <= 30) {
      // Easy: 1-30 -> 3x3
      gridSize = "3,3";
      // Use images 3-30.png, plus elephant/two_lion for 1,2
      if (level == 1) {
        selectedImage = 'assets/images/puzzle/easy/elephant.png';
      } else if (level == 2) {
        selectedImage = 'assets/images/puzzle/easy/two_lion.png';
      } else {
        selectedImage = 'assets/images/puzzle/easy/$level.png';
      }
    } else if (level <= 45) {
      // Medium: 31-45 -> 3x4
      gridSize = "3,4";
      selectedImage = 'assets/images/puzzle/medium/$level.png';
    } else if (level <= 90) {
      // Hard: 46-90 -> 4x5
      gridSize = "4,5";
      selectedImage = 'assets/images/puzzle/hard/$level.jpg';
    } else {
      // Boundary handling: Level > 90
      gridSize = "4,5";
      selectedImage = 'assets/images/puzzle/hard/90.jpg';
    }

    questions.add(Question(
      id: 'puzzle_${level}_jigsaw',
      question: selectedImage,
      options: [gridSize],
      correctAnswer: 'jigsaw_mode',
    ));

    return questions;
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

    // Helper map for country names
    final countryNames = {
      'za': 'South Africa', 'zm': 'Zambia', 'zw': 'Zimbabwe', 'vn': 'Vietnam',
      've': 'Venezuela', 'uz': 'Uzbekistan', 'us': 'United States', 'ua': 'Ukraine',
      'tz': 'Tanzania', 'tw': 'Taiwan', 'th': 'Thailand', 'sy': 'Syria',
      'so': 'Somalia', 'sn': 'Senegal', 'sk': 'Slovakia', 'sg': 'Singapore',
      'se': 'Sweden', 'sa': 'Saudi Arabia', 'ru': 'Russia', 'ro': 'Romania',
      'qa': 'Qatar', 'pt': 'Portugal', 'pl': 'Poland', 'pk': 'Pakistan',
      'ph': 'Philippines', 'om': 'Oman', 'nz': 'New Zealand', 'nr': 'Nauru',
      'np': 'Nepal', 'no': 'Norway', 'nl': 'Netherlands', 'ng': 'Nigeria',
      'mx': 'Mexico', 'mv': 'Maldives', 'mm': 'Myanmar', 'mc': 'Monaco',
      'ma': 'Morocco', 'ly': 'Libya', 'lt': 'Lithuania', 'lk': 'Sri Lanka',
      'lb': 'Lebanon', 'la': 'Laos', 'kz': 'Kazakhstan', 'kw': 'Kuwait',
      'kr': 'South Korea', 'kp': 'North Korea', 'kn': 'Saint Kitts', 'kh': 'Cambodia',
      'ke': 'Kenya', 'jp': 'Japan', 'jm': 'Jamaica', 'it': 'Italy',
      'is': 'Iceland', 'ir': 'Iran', 'iq': 'Iraq', 'in': 'India',
      'ie': 'Ireland', 'id': 'Indonesia', 'gr': 'Greece', 'fr': 'France',
      'fi': 'Finland', 'eu': 'European Union', 'es': 'Spain', 'eg': 'Egypt',
      'dk': 'Denmark', 'de': 'Germany', 'cz': 'Czechia', 'cy': 'Cyprus',
      'co': 'Colombia', 'cn': 'China', 'ch': 'Switzerland', 'ca': 'Canada',
      'be': 'Belgium', 'bd': 'Bangladesh', 'bb': 'Barbados', 'az': 'Azerbaijan',
      'au': 'Australia', 'at': 'Austria', 'ar': 'Argentina', 'ao': 'Angola',
      'af': 'Afghanistan', 'ae': 'UAE', 'al': 'Albania'
    };

    String getCountryName(String code) => countryNames[code.toLowerCase()] ?? code.toUpperCase();

    // Define Flag Pools
    final famous = ['zw', 'za', 'vn', 've', 'uz', 'us', 'ua', 'tw', 'th', 'td', 'sy', 'so', 'sn', 'sk', 'sj', 'sg', 'se', 'sa', 'ru', 'ro', 'qa', 'pt', 'pl', 'pk', 'ph', 'pc', 'om', 'nz', 'nr', 'np', 'no', 'nl', 'ng', 'mx', 'mv', 'mm', 'mc', 'ma', 'ly', 'lt', 'lk', 'lb', 'la', 'kz', 'kw', 'kr', 'kp', 'kn', 'kh', 'ke', 'it', 'is', 'gr', 'fr', 'fi', 'eu', 'gb', 'ge'];
    final common = ['tr', 'ps', 'jp', 'ir', 'iq', 'es', 'eg', 'dz', 'de', 'co', 'cn', 'ch', 'ca', 'bt', 'br', 'be', 'bd', 'bb', 'az', 'au', 'at', 'ar', 'ao', 'al'];
    final r41_70 = ['zm', 'vc', 'va', 'uy', 'tv', 'tt', 'to', 'sx', 'sv', 'ss', 'sm', 'sh-ta', 'sd', 'sc', 'sb', 'rw', 'rs', 'pw', 'pg', 'ni', 'ne', 'nc', 'na', 'mz', 'mq', 'ml', 'mk', 'mf', 'lv', 'li', 'km', 'ic', 'hu', 'hr', 'hn', 'gw', 'gu', 'gt', 'gp', 'gm', 'gi', 'gh', 'gd', 'fo', 'fm', 'fk', 'fj', 'et', 'er', 'eh', 'cz', 'cy', 'cw', 'cr', 'cm', 'ci', 'cf', 'cd', 'bw', 'bv', 'bq', 'bh', 'ai'];
    final r71_90 = ['yt', 'ye', 'xx', 'xk', 'ws', 'wf', 'vu', 'vi', 'vg', 'ug', 'tl', 'tk', 'tj', 'tg', 'tf', 'tc', 'sz', 'st', 'sr', 'sl', 'si', 'sh-hl', 'sh-ac', 're', 'py', 'pr', 'pn', 'pf', 'pe', 'pa', 'nu', 'nf', 'my', 'mw', 'mu', 'mt', 'ms', 'mr', 'mp', 'mo', 'mn', 'mh', 'mg', 'me', 'md', 'lu', 'ls', 'lr', 'lc', 'ky', 'ki', 'kg', 'jo', 'je', 'io', 'im', 'ht', 'gy', 'gs', 'gq', 'gn', 'gl', 'gg', 'gf', 'gb-nir', 'ga', 'es-pv', 'es-ga', 'es-ct', 'ee', 'ec', 'eac', 'do', 'dm', 'dj', 'dg', 'cx', 'cv', 'cu', 'cp', 'cl', 'ck', 'cg', 'cefta', 'cc', 'bz', 'by', 'ax', 'aw', 'as', 'am', 'ag', 'ad'];

    List<String> roundFlags = [];
    
    // Select based on specific distribution requirements
    if (level <= 10) {
      // Common: 2, Famous: 3
      roundFlags.addAll((List.of(common)..shuffle()).take(2));
      roundFlags.addAll((List.of(famous)..shuffle()).take(3));
    } else if (level <= 40) {
      // Common: 1, Famous: 4
      roundFlags.addAll((List.of(common)..shuffle()).take(1));
      roundFlags.addAll((List.of(famous)..shuffle()).take(4));
    } else if (level <= 70) {
      // Famous or Common: 2, 41-70: 3
      List<String> famOrCom = [...famous, ...common];
      roundFlags.addAll((List.of(famOrCom)..shuffle()).take(2));
      roundFlags.addAll((List.of(r41_70)..shuffle()).take(3));
    } else {
      // Famous or Common: 1, 41-70: 2, 71-90: 2
      List<String> famOrCom = [...famous, ...common];
      roundFlags.addAll((List.of(famOrCom)..shuffle()).take(1));
      roundFlags.addAll((List.of(r41_70)..shuffle()).take(2));
      roundFlags.addAll((List.of(r71_90)..shuffle()).take(2));
    }

    roundFlags.shuffle();

    // Create full pool for distractor options
    final fullPool = [...common, ...famous, ...r41_70, ...r71_90];

    for (var flagCode in roundFlags) {
      final correctName = getCountryName(flagCode);
      
      // Find category for image path
      String category = '';
      if (famous.contains(flagCode)) category = 'famous';
      else if (common.contains(flagCode)) category = 'Common';
      else if (r41_70.contains(flagCode)) category = '41-70';
      else if (r71_90.contains(flagCode)) category = '71-90';
      
      String imagePath = 'assets/images/Guessing/Flag 4x3/$category/$flagCode.svg';
      
      // Set for distractor options, ensuring no short-codes
      Set<String> options = {correctName};
      List<String> allFullNames = countryNames.values.toList();
      allFullNames.shuffle();
      
      int i = 0;
      while (options.length < 4 && i < allFullNames.length) {
        String option = allFullNames[i];
        if (option != correctName) {
            options.add(option);
        }
        i++;
      }
      List<String> optionsList = options.toList();
      optionsList.shuffle();

      questions.add(Question(
        id: 'flag_${level}_$flagCode',
        question: 'Which country is this?',
        options: optionsList,
        correctAnswer: correctName,
        imageUrl: imagePath,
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
    List<Question> questions = [];
    for (int i = 0; i < 10; i++) {
      int type;
      if (level <= 10) {
        // Very Easy: Only simple increment/decrement
        type = _random.nextInt(2); 
      } else if (level <= 40) {
        // Medium: Simple Arithmetic + Geometric + Alternating Simple
        type = _random.nextInt(4); 
      } else if (level <= 70) {
        // Hard: Squares, Two-step, Simple Fibonacci
        type = 2 + _random.nextInt(4); 
      } else {
        // Complex: Fibonacci, Two-step, Alternating Multi-step
        type = 4 + _random.nextInt(3); 
      }

      String qText;
      int result;
      String explanation;

      switch (type) {
        case 0: // Very Easy: Small Increment (+1, +2, +5)
          int start = _random.nextInt(10);
          int step = [1, 2, 5][_random.nextInt(3)];
          qText = "$start, ${start + step}, ${start + step * 2}, ...";
          result = start + step * 3;
          explanation = "Each number increases by $step. (${start + step * 2} + $step = $result)";
          break;
        case 1: // Very Easy: Small Decrement (-1, -2)
          int start = _random.nextInt(10) + 10;
          int step = [1, 2][_random.nextInt(2)];
          qText = "$start, ${start - step}, ${start - step * 2}, ...";
          result = start - step * 3;
          explanation = "Each number decreases by $step. (${start - step * 2} - $step = $result)";
          break;
        case 2: // Medium: Larger Arithmetic
          int start = _random.nextInt(50);
          int step = _random.nextInt(10) + 3;
          qText = "$start, ${start + step}, ${start + step * 2}, ...";
          result = start + step * 3;
          explanation = "Each number increases by $step. (${start + step * 2} + $step = $result)";
          break;
        case 3: // Medium: Alternating Simple (+X, -Y)
          int start = _random.nextInt(20) + 10;
          int add = 5;
          int sub = 2;
          // sequence: start, start+add, start+add-sub, start+add-sub+add
          int v1 = start;
          int v2 = v1 + add;
          int v3 = v2 - sub;
          qText = "$v1, $v2, $v3, ...";
          result = v3 + add;
          explanation = "The pattern alternates: add $add, then subtract $sub. Next step is add $add. ($v3 + $add = $result)";
          break;
        case 4: // Hard: Squares
          int start = _random.nextInt(5) + 1;
          qText = "${start * start}, ${(start + 1) * (start + 1)}, ${(start + 2) * (start + 2)}, ...";
          result = (start + 3) * (start + 3);
          explanation = "These are squares: ${start}^2, ${(start + 1)}^2, ${(start + 2)}^2. Next is ${(start + 3)}^2 = $result.";
          break;
        case 5: // Hard: Two-step (*2 + 1)
          int start = _random.nextInt(5) + 1;
          int factor = 2;
          int add = _random.nextInt(3) + 1;
          int v1 = start;
          int v2 = v1 * factor + add;
          int v3 = v2 * factor + add;
          qText = "$v1, $v2, $v3, ...";
          result = v3 * factor + add;
          explanation = "Pattern: Multiply by $factor and add $add. ($v3 × $factor + $add = $result)";
          break;
        case 6: // Complex: Fibonacci
          int a = _random.nextInt(5) + 1;
          int b = _random.nextInt(5) + 1;
          int c = a + b;
          int d = b + c;
          qText = "$a, $b, $c, $d, ...";
          result = c + d;
          explanation = "Each number is the sum of the previous two. ($c + $d = $result)";
          break;
        default:
          int start = _random.nextInt(10);
          int step = 5;
          qText = "$start, ${start + step}, ${start + step * 2}, ...";
          result = start + step * 3;
          explanation = "Add $step every time.";
      }

      List<String> options = _generateOptions(result, result + 20);

      questions.add(Question(
        id: 'sequence_${level}_$i',
        question: "What comes next in the sequence?\n$qText",
        options: options,
        correctAnswer: result.toString(),
        explanation: explanation,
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
