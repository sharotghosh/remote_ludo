import 'package:flutter/material.dart';

import '../connection/local_wifi_transport.dart';
import '../remote/host_session.dart';

/// Phone 1's connection panel: address, PIN, approval and control.
class RemoteDialog extends StatefulWidget {
  const RemoteDialog({required this.host, super.key});

  final HostSession host;

  @override
  State<RemoteDialog> createState() => _RemoteDialogState();
}

class _RemoteDialogState extends State<RemoteDialog> {
  List<String> _addresses = const [];
  String _error = '';

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    try {
      await widget.host.start();
      final found = await LocalWifiTransport.localAddresses();
      if (!mounted) return;
      setState(() {
        _addresses = found;
        _error = found.isEmpty ? 'Turn on Wi-Fi, then reopen this.' : '';
      });
    } catch (e) {
      if (mounted) setState(() => _error = 'Could not start: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    final host = widget.host;
    return ListenableBuilder(
      listenable: host,
      builder: (context, _) => AlertDialog(
        title: const Text('Remote controller'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (_error.isNotEmpty) Text(_error),
              if (!host.connected && !host.approvalWaiting) ...[
                const Text('On Phone 2 enter:'),
                for (final a in _addresses.take(3))
                  SelectableText(a, style: const TextStyle(fontSize: 22)),
                Text('PIN ${host.pin}', style: const TextStyle(fontSize: 22)),
              ],
              if (host.approvalWaiting) ...[
                const Text('A phone wants to control the dice.'),
                Row(
                  children: [
                    FilledButton(
                      onPressed: host.approve,
                      child: const Text('ALLOW'),
                    ),
                    TextButton(
                      onPressed: host.reject,
                      child: const Text('REFUSE'),
                    ),
                  ],
                ),
              ],
              if (host.connected) const Text('Controller connected.'),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Controller may change colours'),
                value: host.allowChanges,
                onChanged: (v) => host.allowChanges = v,
              ),
              if (host.controlled.isNotEmpty)
                OutlinedButton(
                  onPressed: host.releaseControl,
                  child: const Text('Back to normal dice'),
                ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }
}
