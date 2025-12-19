
import '../models/riddle.dart';

class FakeDB {
  static final List<Riddle> riddles = [
    Riddle(
      id: 'R1',
      question: '1,2=3\n4,6=10\n3,3=6\n2,7=?',
      options: ['9','8','10','11'],
      correctIndex: 0,
    ),
    Riddle(
      id: 'R2',
      question: '2,3=7\n5,4=21\n3,3=10\n6,8=?',
      options: ['49','46','48','52'],
      correctIndex: 0,
    ),
    Riddle(
      id: 'R3',
      question: '2,3=7\n3,7=16\n1,1=2\n3,5=?',
      options: ['14','12','13','15'],
      correctIndex: 0,
    ),
    Riddle(
      id: 'R4',
      question: '2,2=6\n4,7=30\n4,1=6\n2,1=?',
      options: ['4','3','5','6'],
      correctIndex: 0,
    ),
    Riddle(
      id: 'R5',
      question: '2,3,5,7,11,__?',
      options: ['13','12','15','17'],
      correctIndex: 0,
    ),
    Riddle(
      id: 'R6',
      question: '2,4,6,8,__?',
      options: ['10','9','11','12'],
      correctIndex: 0,
    ),
    Riddle(
      id: 'R7',
      question: '1,2,3,5,8,13,__?',
      options: ['21','20','22','34'],
      correctIndex: 0,
    ),
    Riddle(
      id: 'R8',
      question: '1123,1231,2311,____?',
      options: ['3112','3121','3211','1321'],
      correctIndex: 0,
    ),
    Riddle(
      id: 'R9',
      question: '4,5,7,10,__?',
      options: ['14','12','13','15'],
      correctIndex: 0,
    ),
    Riddle(
      id: 'R10',
      question: '1,2,4,8,__?',
      options: ['16','12','14','18'],
      correctIndex: 0,
    ),
  ];

  static int attempted = 0;
  static int solved = 0;

  static void recordAttempt(bool correct) {
    attempted++;
    if (correct) solved++;
  }

  static double get accuracy => attempted == 0 ? 0 : (solved / attempted) * 100;
}

class UserStats {
  int attempted = 0;
  int solved = 0;
  double get accuracy => attempted == 0 ? 0 : solved / attempted;
}
