import 'package:bnci/utils/constants/enums.dart';

extension StatusExtension on ConnectionStatus {
  String get readable {
    switch (this) {
      case ConnectionStatus.notYetAccepted:
        return "Not Yet Accepted";
      case ConnectionStatus.pending:
        return "Pending";
      case ConnectionStatus.rejected:
        return "Rejected";
      case ConnectionStatus.added:
        return "Added";
    }
  }
}
