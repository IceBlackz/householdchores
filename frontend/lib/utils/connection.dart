import 'dart:async';
import 'package:pocketbase/pocketbase.dart';

/// Whether the server could not be reached, as opposed to refusing a request.
bool isConnectionError(Object error) =>
    error is TimeoutException ||
    (error is ClientException &&
        (error.statusCode == 0 || error.statusCode >= 502));
