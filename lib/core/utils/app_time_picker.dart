import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

/// Selector de hora en formato 12 h (AM/PM) para formularios de visita.
abstract final class AppTimePicker {
  static Future<TimeOfDay?> show(
    BuildContext context, {
    TimeOfDay? initialTime,
  }) async {
    final base = initialTime ?? TimeOfDay.now();
    final hoy = DateTime.now();
    var seleccionada = DateTime(
      hoy.year,
      hoy.month,
      hoy.day,
      base.hour,
      base.minute,
    );

    return showModalBottomSheet<TimeOfDay>(
      context: context,
      builder: (ctx) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 8),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(ctx),
                      child: const Text('Cancelar'),
                    ),
                    const Text(
                      'Hora de visita',
                      style: TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 16,
                      ),
                    ),
                    TextButton(
                      onPressed: () => Navigator.pop(
                        ctx,
                        TimeOfDay(
                          hour: seleccionada.hour,
                          minute: seleccionada.minute,
                        ),
                      ),
                      child: const Text('Aceptar'),
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 220,
                child: CupertinoDatePicker(
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: false,
                  initialDateTime: seleccionada,
                  onDateTimeChanged: (fecha) => seleccionada = fecha,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  static String format12h(BuildContext context, TimeOfDay hora) {
    return MaterialLocalizations.of(context).formatTimeOfDay(
      hora,
      alwaysUse24HourFormat: false,
    );
  }
}
