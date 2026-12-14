/// PayPal's subscribe buttons. The real ones exist only in the web build;
/// elsewhere (the mobile apps, tests) a placeholder is used, and the apps
/// never show the web checkout (store payment rules).
library;

export 'paypal_buttons_stub.dart' if (dart.library.js_interop) 'paypal_buttons_web.dart';
