// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : building_autocomplete_field.dart
// Created on  : 30/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Building autocomplete form field.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import '../catalog/buildings_catalog.dart';
import '../constants/app_colors.dart';
import '../constants/app_spacing.dart';
import '../constants/app_strings.dart';

class BuildingAutocompleteField extends StatefulWidget {
  final String valorSeleccionado;
  final ValueChanged<String> onSeleccionado;
  final bool soloConsulta;

  const BuildingAutocompleteField({
    super.key,
    required this.valorSeleccionado,
    required this.onSeleccionado,
    this.soloConsulta = false,
  });

  @override
  State<BuildingAutocompleteField> createState() =>
      _BuildingAutocompleteFieldState();
}

class _BuildingAutocompleteFieldState extends State<BuildingAutocompleteField> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  List<String> _opcionesVisibles = [];
  bool _mostrarLista = false;

  @override
  void initState() {
    super.initState();
    _focusNode = FocusNode();
    _controller = TextEditingController(text: _textoInicial());
    _opcionesVisibles = _filtrarCatalogo('');
    _focusNode.addListener(_onFocusChange);
  }

  String _textoInicial() {
    if (widget.valorSeleccionado.isEmpty) return '';
    return BuildingsCatalog.etiquetaUi(widget.valorSeleccionado);
  }

  void _onFocusChange() {
    setState(() {
      _mostrarLista = _focusNode.hasFocus;
      if (_mostrarLista) {
        _opcionesVisibles = _filtrarCatalogo(_controller.text);
      }
    });
  }

  @override
  void didUpdateWidget(BuildingAutocompleteField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.valorSeleccionado != widget.valorSeleccionado) {
      _controller.text = _textoInicial();
    }
  }

  @override
  void dispose() {
    _focusNode.removeListener(_onFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  List<String> _filtrarCatalogo(String texto) {
    if (widget.soloConsulta) {
      return BuildingsCatalog.filtrarConsulta(texto);
    }
    return BuildingsCatalog.filtrar(texto);
  }

  void _filtrar(String texto) {
    setState(() {
      _opcionesVisibles = _filtrarCatalogo(texto);
      _mostrarLista = true;
    });
  }

  bool _esValorValido(String valor) {
    if (widget.soloConsulta) {
      return BuildingsCatalog.esLugarConsultaValido(valor);
    }
    return BuildingsCatalog.esValorValido(valor);
  }

  void _seleccionar(String valorBackend) {
    widget.onSeleccionado(valorBackend);
    _controller.text = BuildingsCatalog.etiquetaUi(valorBackend);
    _focusNode.unfocus();
    setState(() => _mostrarLista = false);
  }

  void _limpiar() {
    _controller.clear();
    widget.onSeleccionado('');
    _filtrar('');
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        TextFormField(
          controller: _controller,
          focusNode: _focusNode,
          decoration: InputDecoration(
            labelText: AppStrings.labelLugarEncuentroEdificio,
            prefixIcon: const Icon(Icons.location_on_outlined),
            hintText: 'Escriba para buscar...',
            suffixIcon: widget.valorSeleccionado.isNotEmpty
                ? IconButton(
                    icon: const Icon(Icons.clear, size: 20),
                    onPressed: _limpiar,
                  )
                : const Icon(Icons.search, size: 20),
          ),
          validator: (_) {
            if (!_esValorValido(widget.valorSeleccionado)) {
              return widget.soloConsulta
                  ? 'Seleccione Centro de Información o Desarrollo Académico'
                  : 'Seleccione un lugar de la lista';
            }
            return null;
          },
          onChanged: (texto) {
            if (_esValorValido(widget.valorSeleccionado) &&
                BuildingsCatalog.etiquetaUi(widget.valorSeleccionado) != texto) {
              widget.onSeleccionado('');
            }
            _filtrar(texto);
          },
          onTap: () {
            setState(() {
              _mostrarLista = true;
              _opcionesVisibles = _filtrarCatalogo(_controller.text);
            });
          },
        ),
        if (_mostrarLista && _opcionesVisibles.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.xs),
          Material(
            elevation: 3,
            borderRadius: BorderRadius.circular(AppSpacing.radiusSmall),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 220),
              child: ListView.separated(
                shrinkWrap: true,
                padding: EdgeInsets.zero,
                itemCount: _opcionesVisibles.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final opcion = _opcionesVisibles[index];
                  final seleccionada = opcion == widget.valorSeleccionado;
                  return ListTile(
                    dense: true,
                    selected: seleccionada,
                    selectedTileColor:
                        AppColors.primaryCoral.withValues(alpha: 0.12),
                    title: Text(
                      BuildingsCatalog.etiquetaUi(opcion),
                      style: const TextStyle(fontSize: 14),
                    ),
                    onTap: () => _seleccionar(opcion),
                  );
                },
              ),
            ),
          ),
        ],
      ],
    );
  }
}
