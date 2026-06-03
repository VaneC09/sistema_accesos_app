// =============================================================================
// Company     : OMEGA
// Project     : ACC — Access and Visit Management System
// File        : new_visit_request_wrapper.dart
// Created on  : 23/05/2026
// Created by  : Omega Company Team
// Reviewed by : Pending QA
// Description : Wrapper injecting visit request BLoC.
// Changelog   :
//   - ACC-032 | 30/05/2026 | Team | Standard English prologue (MPF §4.1)
// =============================================================================

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../features/visit_request/bloc/visit_request_bloc.dart';
import '../../features/visit_request/data/visit_request_repository.dart';
import '../../features/visit_request/presentation/screens/visit_request_screen.dart';

class NewVisitRequestWrapper extends StatelessWidget {
  const NewVisitRequestWrapper({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VisitRequestBloc(
        repository: VisitRequestRepository(),
      ),
      child: const VisitRequestScreen(),
    );
  }
}