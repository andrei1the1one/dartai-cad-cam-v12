/// Common boundary for machine-specific NC emitters.
/// Implementations must be deterministic and versioned; AI is not a post.
class PostprocessorContext {
  const PostprocessorContext({
    required this.machineId,
    required this.controllerId,
    required this.units,
    required this.axes,
    required this.machineConfiguration,
  });
  final String machineId;
  final String controllerId;
  final String units;
  final Set<String> axes;
  final Map<String, Object?> machineConfiguration;
}

class PostprocessorCapability {
  const PostprocessorCapability({
    required this.technology,
    required this.axes,
    required this.supportedOperations,
  });
  final String technology;
  final Set<String> axes;
  final Set<String> supportedOperations;
}

class PostprocessorDiagnostic {
  const PostprocessorDiagnostic({
    required this.code,
    required this.message,
    this.isError = true,
  });
  final String code;
  final String message;
  final bool isError;
}

class PostprocessorResult {
  const PostprocessorResult({required this.nc, required this.diagnostics});
  final String nc;
  final List<PostprocessorDiagnostic> diagnostics;
  bool get hasErrors => diagnostics.any((item) => item.isError);
}

/// Contract to be implemented by each validated machine/controller adapter.
/// Returning NC does not imply machine safety or production approval.
abstract interface class MachinePostprocessor {
  String get id;
  String get version;
  PostprocessorCapability get capability;

  List<PostprocessorDiagnostic> validateContext(PostprocessorContext context);

  PostprocessorResult generate({
    required PostprocessorContext context,
    required Map<String, Object?> camJob,
  });
}
