import 'demo_signal_source.dart'
    if (dart.library.io) 'real_signal_source.dart'
    as impl;
import 'signal_source.dart';

/// Real WiFi RSSI on mobile/desktop, synthetic signal on the web.
SignalSource createDefaultSignalSource() => impl.createSignalSource();
