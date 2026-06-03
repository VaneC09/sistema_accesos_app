// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : notification_service.dart
// Created on  : 29/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Firebase + local push notification service.
// Changelog   :
//   - ACC-033 | 30/05/2026 | Team | English docs and MPF prologue (layers)
// =============================================================================

import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import '../../../core/errors/app_logger.dart';
import 'notification_model.dart';

// Import Firebase only when available in the project.
// If not integrated yet, keep TODO blocks and use BLoC polling.
// import 'package:firebase_core/firebase_core.dart';
// import 'package:firebase_messaging/firebase_messaging.dart';

// ── Android channel constants ────────────────────────────────────────────────

const _kCanalId     = 'accesos_visitas_canal';
const _kCanalNombre = 'Accesos y Visitas';
const _kCanalDesc   = 'Notificaciones de control de acceso';

// ── Background handler (must be top-level) ───────────────────────────────────
// @pragma('vm:entry-point')
// Future<void> _firebaseBackgroundHandler(RemoteMessage message) async {
//   await Firebase.initializeApp();
//   NotificationService.instancia._procesarMensajeFirebase(message);
// }

// ─────────────────────────────────────────────────────────────────────────────

class NotificationService {
  static const String _modulo = 'NOTIFICATION_SERVICE';

  NotificationService._();
  static final NotificationService instancia = NotificationService._();

  final FlutterLocalNotificationsPlugin _localNotifications =
  FlutterLocalNotificationsPlugin();

  // Callback when user taps a local/push notification.
  // UI listens to navigate to the correct screen.
  Function(NotificationModel)? onNotificacionTocada;

  // Callback when a foreground notification arrives.
  Function(NotificationModel)? onNotificacionRecibida;

  bool _inicializado = false;

  // ── Initialize ───────────────────────────────────────────────────────────

  Future<void> inicializar() async {
    if (_inicializado) return;

    await _inicializarNotificacionesLocales();

    // TODO: uncomment when Firebase is integrated
    // FirebaseMessaging.onBackgroundMessage(_firebaseBackgroundHandler);
    // await _inicializarFirebase();

    _inicializado = true;
    AppLogger.info(_modulo, 'NotificationService inicializado (modo polling)');
  }

  // ── Local notifications ──────────────────────────────────────────────────

  Future<void> _inicializarNotificacionesLocales() async {
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    const iosInit = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings = InitializationSettings(
      android: androidInit,
      iOS: iosInit,
    );

    await _localNotifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onToqueNotificacionLocal,
    );

    // Crear canal de alta importancia en Android
    if (Platform.isAndroid) {
      const canal = AndroidNotificationChannel(
        _kCanalId,
        _kCanalNombre,
        description: _kCanalDesc,
        importance: Importance.high,
        playSound: true,
        enableVibration: true,
      );
      await _localNotifications
          .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>()
          ?.createNotificationChannel(canal);
    }

    // Permisos iOS
    if (Platform.isIOS) {
      await _localNotifications
          .resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>()
          ?.requestPermissions(alert: true, badge: true, sound: true);
    }
  }

  void _onToqueNotificacionLocal(NotificationResponse response) {
    final payload = response.payload;
    if (payload == null || payload.isEmpty) return;

    AppLogger.info(_modulo, 'Notificación local tocada — payload: $payload');

    try {
      // Payload is the notification type as string
      // UI layer uses this callback to navigate
      final notificacion = NotificationModel(
        id: 'local_${DateTime.now().millisecondsSinceEpoch}',
        tipo: _tipoDesdeString(payload),
        titulo: '',
        mensaje: '',
        fecha: DateTime.now(),
      );
      onNotificacionTocada?.call(notificacion);
    } catch (e) {
      AppLogger.error(_modulo, 'Error al procesar toque: $e');
    }
  }

  // ── Show local notification ─────────────────────────────────────────────

  Future<void> mostrarNotificacionLocal({
    required String titulo,
    required String mensaje,
    required String tipo,       // valor de TipoNotificacion como string
    int? idNotificacion,
  }) async {
    AppLogger.info(_modulo, 'Mostrando notificación local: $titulo');

    const androidDetalles = AndroidNotificationDetails(
      _kCanalId,
      _kCanalNombre,
      channelDescription: _kCanalDesc,
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
    );

    const iosDetalles = DarwinNotificationDetails(
      presentAlert: true,
      presentBadge: true,
      presentSound: true,
    );

    const detalles = NotificationDetails(
      android: androidDetalles,
      iOS: iosDetalles,
    );

    await _localNotifications.show(
      idNotificacion ?? DateTime.now().millisecondsSinceEpoch % 100000,
      titulo,
      mensaje,
      detalles,
      payload: tipo,
    );
  }

  // ── Show actionable notification ────────────────────────────────────────
  // Convenience method for the two key system notification types.

  Future<void> notificarIngresoVisitante({
    required String nombreVisitante,
    required String area,
    int? idNotificacion,
  }) async {
    await mostrarNotificacionLocal(
      titulo: '🟢 Visitante en camino',
      mensaje:
      '$nombreVisitante acaba de ingresar${area.isNotEmpty ? ' por $area' : ''}.',
      tipo: 'visitante_ingreso',
      idNotificacion: idNotificacion,
    );
  }

  Future<void> notificarSolicitudExtension({
    required String nombreVisitante,
    required String folio,
    int? idNotificacion,
  }) async {
    await mostrarNotificacionLocal(
      titulo: '⚠️ Solicitud de tiempo extra',
      mensaje:
      '$nombreVisitante llegó fuera de horario ($folio). Revisa y decide si autorizar.',
      tipo: 'solicitud_extension',
      idNotificacion: idNotificacion,
    );
  }

  // ── Firebase (uncomment when integrated) ────────────────────────────────

  // Future<void> _inicializarFirebase() async {
  //   final messaging = FirebaseMessaging.instance;
  //
  //   await messaging.requestPermission(alert: true, badge: true, sound: true);
  //
  //   // Primer plano
  //   FirebaseMessaging.onMessage.listen((RemoteMessage message) {
  //     _procesarMensajeFirebase(message);
  //   });
  //
  //   // App en background, usuario toca notificación
  //   FirebaseMessaging.onMessageOpenedApp.listen((RemoteMessage message) {
  //     _procesarMensajeFirebase(message, tocado: true);
  //   });
  //
  //   // App cerrada, usuario toca notificación
  //   final inicial = await messaging.getInitialMessage();
  //   if (inicial != null) {
  //     _procesarMensajeFirebase(inicial, tocado: true);
  //   }
  // }

  // void _procesarMensajeFirebase(RemoteMessage message, {bool tocado = false}) {
  //   AppLogger.info(_modulo, 'Mensaje Firebase: ${message.data}');
  //
  //   try {
  //     final datos = {
  //       ...message.data,
  //       'titulo': message.notification?.title ?? '',
  //       'mensaje': message.notification?.body  ?? '',
  //     };
  //
  //     final notificacion = NotificationModel.fromJson(datos);
  //
  //     if (tocado) {
  //       onNotificacionTocada?.call(notificacion);
  //     } else {
  //       onNotificacionRecibida?.call(notificacion);
  //       // Mostrar cabecera local mientras la app está en primer plano
  //       mostrarNotificacionLocal(
  //         titulo: notificacion.titulo,
  //         mensaje: notificacion.mensaje,
  //         tipo: message.data['tipo'] ?? '',
  //       );
  //     }
  //   } catch (e) {
  //     AppLogger.error(_modulo, 'Error procesando mensaje Firebase: $e');
  //   }
  // }

  // ── FCM token ────────────────────────────────────────────────────────────

  Future<String?> obtenerToken() async {
    // TODO: return await FirebaseMessaging.instance.getToken();
    AppLogger.info(_modulo, 'Token FCM — usando polling como alternativa');
    return null;
  }

  // ── Helper ────────────────────────────────────────────────────────────────

  TipoNotificacion _tipoDesdeString(String tipo) {
    switch (tipo) {
      case 'visitante_ingreso':
        return TipoNotificacion.visitanteIngreso;
      case 'solicitud_extension':
        return TipoNotificacion.solicitudExtension;
      case 'extension_tiempo_vencido':
        return TipoNotificacion.extensionTiempoVencido;
      case 'qr_expirado_tolerancia':
        return TipoNotificacion.qrExpiradoTolerancia;
      case 'visitante_salida':
        return TipoNotificacion.visitanteSalida;
      case 'autorizada':
      case 'solicitud_autorizada':
        return TipoNotificacion.solicitudAutorizada;
      case 'rechazada':
      case 'solicitud_rechazada':
        return TipoNotificacion.solicitudRechazada;
      default:
        return TipoNotificacion.nuevaSolicitudPendiente;
    }
  }
}