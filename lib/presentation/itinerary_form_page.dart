import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_ai/firebase_ai.dart';
import 'package:myapp/presentation/itinerary_options_page.dart';

class ItineraryFormPage extends StatefulWidget {
  const ItineraryFormPage({super.key});

  @override
  State<ItineraryFormPage> createState() => _ItineraryFormPageState();
}

class _ItineraryFormPageState extends State<ItineraryFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _destinationController = TextEditingController();
  final _budgetController = TextEditingController();
  DateTime? _startDate;
  DateTime? _endDate;
  bool _isLoading = false;

  Future<void> _selectDate(
    BuildContext context, {
    required bool isStartDate,
  }) async {
    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: isStartDate
          ? (_startDate ?? DateTime.now())
          : (_endDate ?? _startDate ?? DateTime.now()),
      firstDate: DateTime(2024),
      lastDate: DateTime(2030),
    );
    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  Future<void> _generateItinerary() async {
    if (_formKey.currentState!.validate() &&
        _startDate != null &&
        _endDate != null) {
      setState(() => _isLoading = true);

      try {
        // Correction: Use FirebaseAI.instance instead of FirebaseVertexAI
        final model =
            FirebaseAI.instance.generativeModel(model: 'gemini-1.5-flash');

        final prompt =
            'Genera tres opciones de itinerario (Económico, Intermedio y Confort) '
            'para un viaje a ${_destinationController.text} '
            'desde ${DateFormat('yyyy-MM-dd').format(_startDate!)} hasta ${DateFormat('yyyy-MM-dd').format(_endDate!)} '
            'con un presupuesto total de ${_budgetController.text} soles. '
            'Incluye hospedaje, actividades y comidas con precios estimados. '
            'Devuelve el resultado como un objeto JSON con tres claves: economic, intermediate y comfort. '
            'Cada clave debe incluir: alojamiento, actividades y comidas.';

        final response = await model.generateContent([Content.text(prompt)]);
        final responseText = response.text;

        if (responseText != null && responseText.trim().isNotEmpty) {
          final itineraryOptions =
              jsonDecode(responseText) as Map<String, dynamic>;
          if (!mounted) return;

          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) =>
                  ItineraryOptionsPage(itineraryOptions: itineraryOptions),
            ),
          );
        } else {
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                'No se pudo generar el itinerario. Inténtalo de nuevo.',
              ),
            ),
          );
        }
      } catch (e) {
        if (!mounted) return;
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text('Ocurrió un error: $e')));
      } finally {
        setState(() => _isLoading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Crea tu Itinerario')),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              TextFormField(
                controller: _destinationController,
                decoration: const InputDecoration(labelText: 'Destino'),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Ingresa un destino' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _budgetController,
                decoration: const InputDecoration(
                  labelText: 'Presupuesto (en soles)',
                ),
                keyboardType: TextInputType.number,
                validator: (value) => value == null || value.isEmpty
                    ? 'Ingresa tu presupuesto'
                    : null,
              ),
              const SizedBox(height: 24),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  Column(
                    children: [
                      ElevatedButton(
                        onPressed: () =>
                            _selectDate(context, isStartDate: true),
                        child: const Text('Fecha de inicio'),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _startDate == null
                            ? 'No seleccionada'
                            : DateFormat('yyyy-MM-dd').format(_startDate!),
                      ),
                    ],
                  ),
                  Column(
                    children: [
                      ElevatedButton(
                        onPressed: () =>
                            _selectDate(context, isStartDate: false),
                        child: const Text('Fecha final'),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _endDate == null
                            ? 'No seleccionada'
                            : DateFormat('yyyy-MM-dd').format(_endDate!),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 32),
              Center(
                child: _isLoading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _generateItinerary,
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 40,
                            vertical: 15,
                          ),
                          textStyle: const TextStyle(fontSize: 16),
                        ),
                        child: const Text('Generar Itinerario'),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}