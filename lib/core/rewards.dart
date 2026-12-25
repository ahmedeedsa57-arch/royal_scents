/// كل أرقام النقاط والسحب في مكان واحد، عدّلها من هنا
class Rewards {
  static const prize = 'iPhone 18 Pro Max';
  static const pointsPerDollar = 1; // كل 1$ شراء = 1 نقطة
  static const pointsForOneDollar = 20; // كل 20 نقطة = خصم 1$

  static int earned(double paid) => (paid * pointsPerDollar).floor();
  static double discount(int points) => points / pointsForOneDollar;

  /// أكبر عدد نقاط يمكن استخدامه في هذا الطلب
  static int usable(int balance, double total) {
    final max = (total * pointsForOneDollar).floor();
    return balance < max ? balance : max;
  }
}
