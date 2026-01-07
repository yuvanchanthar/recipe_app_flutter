import 'dart:async';
import 'package:internet_connection_checker/internet_connection_checker.dart';

class ConnectivityService {
  final InternetConnectionChecker _checker = InternetConnectionChecker();

  Future<bool> get isConnected => _checker.hasConnection;

  Stream<InternetConnectionStatus> get onStatusChange => _checker.onStatusChange;
}
