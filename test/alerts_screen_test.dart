// La pestaña "Umbrales" es solo para el docente.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:agrogestion/logic/alert_service.dart';
import 'package:agrogestion/ui/alerts_screen.dart';

import 'alert_service_test.dart' show FakeThresholds, FakeAlerts;

void main() {
  Future<AlertService> service() async {
    final s = AlertService(thresholds: FakeThresholds(), alerts: FakeAlerts());
    await s.attachDevice(1);
    return s;
  }

  testWidgets('el estudiante solo ve las notificaciones (sin Umbrales)',
      (tester) async {
    final s = await service();
    await tester.pumpWidget(MaterialApp(
      home: AlertsScreen(service: s, canEditThresholds: false),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Gestión de Alertas'), findsOneWidget);
    expect(find.text('Umbrales'), findsNothing);
    expect(find.byType(TabBar), findsNothing);
    expect(find.text('Configuración de Umbrales'), findsNothing);
    expect(find.text('Guardar Configuración'), findsNothing);
    expect(find.textContaining('No hay alertas registradas'), findsOneWidget);
  });

  testWidgets('por defecto (sin indicar el rol) tampoco se muestran los umbrales',
      (tester) async {
    final s = await service();
    await tester.pumpWidget(MaterialApp(home: AlertsScreen(service: s)));
    await tester.pumpAndSettle();
    expect(find.text('Umbrales'), findsNothing);
  });

  testWidgets('el docente ve las dos pestañas y puede abrir Umbrales',
      (tester) async {
    final s = await service();
    await tester.pumpWidget(MaterialApp(
      home: AlertsScreen(service: s, canEditThresholds: true),
    ));
    await tester.pumpAndSettle();

    expect(find.text('Notificaciones'), findsOneWidget);
    expect(find.text('Umbrales'), findsOneWidget);

    await tester.tap(find.text('Umbrales'));
    await tester.pumpAndSettle();
    expect(find.text('Configuración de Umbrales'), findsOneWidget);
    expect(find.text('Guardar Configuración'), findsOneWidget);
  });
}
