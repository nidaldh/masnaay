import 'transformation_input.dart';
import 'transformation_output.dart';

class ProductTransformation {
  final int id;
  final String? notes;
  final String? status;
  final DateTime transformationDate;
  final String costAllocationMethod;
  final DateTime createdAt;
  final DateTime updatedAt;
  final List<TransformationInput> inputs;
  final List<TransformationOutput> outputs;

  ProductTransformation({
    required this.id,
    this.notes,
    this.status,
    required this.transformationDate,
    required this.costAllocationMethod,
    required this.createdAt,
    required this.updatedAt,
    required this.inputs,
    required this.outputs,
  });

  factory ProductTransformation.fromJson(Map<String, dynamic> json) {
    // Parse inputs list
    var inputsList = json['inputs'] as List? ?? [];
    List<TransformationInput> inputs = inputsList
        .map((i) => TransformationInput.fromJson(i as Map<String, dynamic>))
        .toList();

    // Parse outputs list
    var outputsList = json['outputs'] as List? ?? [];
    List<TransformationOutput> outputs = outputsList
        .map((o) => TransformationOutput.fromJson(o as Map<String, dynamic>))
        .toList();

    return ProductTransformation(
      id: json['id'] as int,
      notes: json['notes'] as String?,
      status: json['status'] as String?,
      // Use tryParse for robust date handling, provide default or handle error
      transformationDate:
          DateTime.tryParse(json['transformation_date'] as String? ?? '') ??
              DateTime.now(),
      costAllocationMethod: json['cost_allocation_method'] as String,
      createdAt: DateTime.tryParse(json['created_at'] as String? ?? '') ??
          DateTime.now(),
      updatedAt: DateTime.tryParse(json['updated_at'] as String? ?? '') ??
          DateTime.now(),
      inputs: inputs,
      outputs: outputs,
    );
  }
}
