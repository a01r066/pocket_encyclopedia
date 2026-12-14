import 'dart:async';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:material_ui/material_ui.dart';
import 'package:web/web.dart' as web;

import '../../../../l10n/l10n.dart';

/// PayPal's JS SDK buttons inside a platform view (web build only).
class PaypalButtons extends StatefulWidget {
  const PaypalButtons({
    super.key,
    required this.clientId,
    required this.planId,
    required this.customId,
    required this.currency,
    required this.languageCode,
    required this.onApproved,
    required this.onError,
  });

  final String clientId;
  final String planId;
  final String customId;
  final String currency;
  final String languageCode;
  final ValueChanged<String> onApproved;
  final VoidCallback onError;

  @override
  State<PaypalButtons> createState() => _PaypalButtonsState();
}

class _PaypalButtonsState extends State<PaypalButtons> {
  late Future<JSObject> _sdk = _loadSdk(widget.clientId, widget.currency, widget.languageCode);

  @override
  void didUpdateWidget(PaypalButtons old) {
    super.didUpdateWidget(old);
    if (old.clientId != widget.clientId) {
      _sdk = _loadSdk(widget.clientId, widget.currency, widget.languageCode);
    }
  }

  void _render(web.HTMLElement host, JSObject paypal) {
    final options = <String, Object?>{
      'style': {'layout': 'vertical', 'shape': 'pill', 'label': 'subscribe'},
    }.jsify()! as JSObject;
    options['createSubscription'] = ((JSAny? data, JSObject actions) {
      final subscription = actions['subscription']! as JSObject;
      return subscription.callMethod<JSAny?>(
        'create'.toJS,
        {
          'plan_id': widget.planId,
          'custom_id': widget.customId,
          'application_context': {'shipping_preference': 'NO_SHIPPING', 'brand_name': 'Pocket Encyclopedia'},
        }.jsify(),
      );
    }).toJS;
    options['onApprove'] = ((JSObject data, JSAny? actions) {
      final id = (data['subscriptionID'] as JSString?)?.toDart;
      if (id != null) widget.onApproved(id);
    }).toJS;
    options['onError'] = ((JSAny? error) => widget.onError()).toJS;
    final buttons = paypal.callMethod<JSObject>('Buttons'.toJS, options);
    buttons.callMethod<JSPromise<JSAny?>>('render'.toJS, host).toDart.catchError((Object _) {
      widget.onError();
      return null;
    });
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<JSObject>(
    future: _sdk,
    builder: (context, snap) {
      if (snap.hasError) {
        return Text(context.l10n.webPayLoadFailed, style: TextStyle(color: Theme.of(context).colorScheme.error));
      }
      if (!snap.hasData) {
        return const SizedBox(height: 56, child: Center(child: CircularProgressIndicator()));
      }
      return SizedBox(
        // Room for the PayPal and card buttons in the vertical layout.
        height: 160,
        child: HtmlElementView.fromTagName(
          key: ValueKey('${widget.planId}/${widget.customId}'),
          tagName: 'div',
          onElementCreated: (element) {
            final host = element as web.HTMLElement;
            host.style
              ..width = '100%'
              ..height = '100%'
              ..overflow = 'auto';
            _render(host, snap.data!);
          },
        ),
      );
    },
  );
}

Future<JSObject>? _loading;
String? _loadedFor;

/// Adds PayPal's script once per client id and waits for `window.paypal`.
Future<JSObject> _loadSdk(String clientId, String currency, String languageCode) {
  final key = '$clientId/$currency';
  if (_loading != null && _loadedFor == key) return _loading!;
  _loadedFor = key;
  final done = Completer<JSObject>();
  final query = Uri(queryParameters: {
    'client-id': clientId,
    'vault': 'true',
    'intent': 'subscription',
    'components': 'buttons',
    'currency': currency,
    'locale': languageCode == 'vi' ? 'vi_VN' : 'en_US',
  }).query;
  final script = web.HTMLScriptElement()
    ..src = 'https://www.paypal.com/sdk/js?$query'
    ..async = true;
  script.onload = ((web.Event _) {
    final paypal = web.window['paypal'];
    if (paypal.isUndefinedOrNull) {
      _loading = null;
      done.completeError(StateError('PayPal SDK missing'));
    } else {
      done.complete(paypal);
    }
  }).toJS;
  script.onerror = ((web.Event _) {
    _loading = null;
    done.completeError(StateError('PayPal SDK failed to load'));
  }).toJS;
  web.document.head!.append(script);
  return _loading = done.future;
}
