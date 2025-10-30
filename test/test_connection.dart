import 'package:bukidlink/services/bukidlink_service.dart';

void main() async {
  final connected = await BukidLinkService.pingServer();
  if (connected) {
    print("The BukidLink is connected succesfully");
    final products = await BukidLinkService.getItemsByCategory("fruits");
    for (var p in products) {
      print("${p.name} - ₱${p.price}");
    }
  } else {
    print("Failed to connect");
  }
}
