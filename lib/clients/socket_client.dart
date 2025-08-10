import 'package:google_docs_clone/constants.dart';
import 'package:socket_io_client/socket_io_client.dart' as io;

class SocketClient {
  io.Socket? socket;
  static SocketClient? _instance;
  SocketClient._internal() {
    socket = io.io(host, <String, dynamic>{
      'transports': ['websocket'],
      'autoConnect': false,
    });
    socket!.connect();

    socket!.onConnect((_) {
      print('✅ Connected to server');
    });

    socket!.onConnectError((data) {
      print('❌ Connect Error: $data');
    });

    socket!.onError((data) {
      print('❌ General Error: $data');
    });

    socket!.onDisconnect((_) {
      print('⚠️ Disconnected from server');
    });
  }
  static SocketClient get instance {
    _instance ??= SocketClient._internal();
    return _instance!;
  }
}
