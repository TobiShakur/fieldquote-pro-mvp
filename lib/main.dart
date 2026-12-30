import 'package:flutter/foundation.dart';
import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import 'app.dart';
import 'core/data/fieldquote_store.dart';
import 'core/platform/app_ready_notifier.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  if (kIsWeb) {
    SemanticsBinding.instance.ensureSemantics();
  }

  runApp(
    FieldQuoteApp(
      store: FieldQuoteStore.seeded(),
      ownsStore: true,
    ),
  );
  WidgetsBinding.instance.addPostFrameCallback((_) {
    notifyAppReady();
  });
}
