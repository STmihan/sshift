import 'title_fit.dart';

abstract interface class CellTextMetrics {
  TitleFit? fitShiftTitle(String title, {required double maxHeight});

  TitleFit? fitEventTitle(String title, {required double maxHeight, required int maxLines});
}
