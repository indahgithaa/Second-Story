import 'dart:math';

class OrderUtil {
  static String generateOrderNumber() {
    final now = DateTime.now();
    final dateStr = '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    
    final random = Random();
    final randomNum = random.nextInt(90000) + 10000;
    
    return 'ORD-$dateStr-$randomNum';
  }

  static String generateDetailedOrderNumber() {
    final now = DateTime.now();
    final dateStr = '${now.year}'
        '${now.month.toString().padLeft(2, '0')}'
        '${now.day.toString().padLeft(2, '0')}';
    
    final timeStr = '${now.hour.toString().padLeft(2, '0')}'
        '${now.minute.toString().padLeft(2, '0')}'
        '${now.second.toString().padLeft(2, '0')}';
    
    final random = Random();
    final randomNum = random.nextInt(900) + 100; 
    
    return 'ORD-$dateStr-$timeStr-$randomNum';
  }
}
