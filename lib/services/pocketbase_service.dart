import 'package:pocketbase/pocketbase.dart';

class PocketBaseService {
  static const String baseUrl = 'https://pocketbase.axchisan.com'; 

  late final PocketBase pb;

  PocketBaseService() {
    pb = PocketBase(baseUrl);
  }

  // Para usar en toda la app
  PocketBase get instance => pb;
}