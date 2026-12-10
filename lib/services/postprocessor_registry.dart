import 'haas_ds30y_post.dart';
import 'post_processor.dart';
import 'victor_fanuc_post.dart';

/// Catalog de dialecte și adaptoare postprocesor.
/// A fi prezent în catalog NU înseamnă că postprocesorul este validat industrial.
enum PostprocessorStatus { integrated, externalEngine, adapterRequired, machineSpecific }

class PostprocessorDescriptor {
  const PostprocessorDescriptor({
    required this.id,
    required this.label,
    required this.technology,
    required this.status,
    required this.notes,
  });
  final String id;
  final String label;
  final String technology;
  final PostprocessorStatus status;
  final String notes;
}

class PostprocessorRegistry {
  static const all = <PostprocessorDescriptor>[
    PostprocessorDescriptor(id: 'haas_ds30y', label: 'Haas DS-30Y / NGC', technology: 'turning,mill-turn', status: PostprocessorStatus.integrated, notes: 'Post existent în proiect; necesită validare pe configurația exactă.'),
    PostprocessorDescriptor(id: 'victor_vturn_a26y_fanuc', label: 'Victor Vturn A26Y / Fanuc 0i-TF', technology: 'turning,mill-turn', status: PostprocessorStatus.integrated, notes: 'Post existent în proiect; fără subarbore conform profilului cunoscut.'),
    PostprocessorDescriptor(id: 'fanuc_turning', label: 'Fanuc Turning', technology: 'turning', status: PostprocessorStatus.machineSpecific, notes: 'Dialect comun; ciclurile, opțiunile și M-code diferă între mașini.'),
    PostprocessorDescriptor(id: 'fanuc_milling', label: 'Fanuc Milling', technology: 'milling,machining-center', status: PostprocessorStatus.adapterRequired, notes: 'Necesită mapare de axe, macro-uri, tool change și opțiuni control.'),
    PostprocessorDescriptor(id: 'haas_mill', label: 'Haas Mill / NGC', technology: 'milling,machining-center', status: PostprocessorStatus.adapterRequired, notes: 'Post separat pentru freză; nu reutiliza automat post-ul de strung.'),
    PostprocessorDescriptor(id: 'siemens_840d', label: 'Siemens SINUMERIK 840D', technology: 'turning,milling,mill-turn', status: PostprocessorStatus.adapterRequired, notes: 'Dialect și cicluri Siemens; validare pe versiunea NC și mașină.'),
    PostprocessorDescriptor(id: 'heidenhain', label: 'Heidenhain TNC', technology: 'milling,machining-center', status: PostprocessorStatus.adapterRequired, notes: 'Limbaj conversațional și ISO; configurație dependentă de control.'),
    PostprocessorDescriptor(id: 'mitsubishi', label: 'Mitsubishi M80/M800', technology: 'turning,milling', status: PostprocessorStatus.adapterRequired, notes: 'Necesită profil exact de control și opțiuni.'),
    PostprocessorDescriptor(id: 'linuxcnc', label: 'LinuxCNC RS-274', technology: 'turning,milling,router,plasma', status: PostprocessorStatus.externalEngine, notes: 'Integrare prin post și simulator extern; licență GPL.'),
    PostprocessorDescriptor(id: 'grbl', label: 'GRBL', technology: 'router,laser,plasma', status: PostprocessorStatus.externalEngine, notes: 'Post pentru subsetul de G-code și limitele firmware-ului.'),
    PostprocessorDescriptor(id: 'grblhal', label: 'grblHAL', technology: 'router,milling,laser', status: PostprocessorStatus.adapterRequired, notes: 'Configurație dependentă de placă și firmware.'),
    PostprocessorDescriptor(id: 'mach3_mach4', label: 'Mach3/Mach4', technology: 'milling,router,plasma', status: PostprocessorStatus.externalEngine, notes: 'FreeCAD CAM distribuie posturi pentru Mach3/Mach4.'),
    PostprocessorDescriptor(id: 'centroid', label: 'Centroid', technology: 'milling', status: PostprocessorStatus.externalEngine, notes: 'Post disponibil în ecosistemul FreeCAD CAM; verifică generația controlului.'),
    PostprocessorDescriptor(id: 'dynapath', label: 'Dynapath', technology: 'milling', status: PostprocessorStatus.externalEngine, notes: 'Post disponibil în ecosistemul FreeCAD CAM.'),
    PostprocessorDescriptor(id: 'phillips', label: 'Phillips', technology: 'milling', status: PostprocessorStatus.externalEngine, notes: 'Post disponibil în ecosistemul FreeCAD CAM.'),
    PostprocessorDescriptor(id: 'opensbp', label: 'OpenSBP', technology: 'router', status: PostprocessorStatus.externalEngine, notes: 'Format pentru anumite routere; confirmă controlerul.'),
    PostprocessorDescriptor(id: 'smoothie', label: 'Smoothie', technology: 'router,laser', status: PostprocessorStatus.externalEngine, notes: 'Dialect pentru firmware compatibil.'),
    PostprocessorDescriptor(id: 'uccnc', label: 'UCCNC', technology: 'milling,router', status: PostprocessorStatus.externalEngine, notes: 'Post disponibil în ecosistemul FreeCAD CAM.'),
    PostprocessorDescriptor(id: 'jtech_laser', label: 'J Tech Laser', technology: 'laser', status: PostprocessorStatus.externalEngine, notes: 'Post laser din ecosistemul FreeCAD CAM.'),
    PostprocessorDescriptor(id: 'edm_wire', label: 'Wire EDM generic', technology: 'edm', status: PostprocessorStatus.adapterRequired, notes: 'Nu există dialect universal; producătorul și controlul sunt obligatorii.'),
    PostprocessorDescriptor(id: 'waterjet_generic', label: 'Waterjet generic', technology: 'waterjet', status: PostprocessorStatus.adapterRequired, notes: 'Post specific controllerului, capului și compensării jetului.'),
    PostprocessorDescriptor(id: 'plasma_generic', label: 'Plasma generic', technology: 'plasma', status: PostprocessorStatus.adapterRequired, notes: 'Pierce, THC, kerf și M-code depind de controler.'),
    PostprocessorDescriptor(id: 'additive_gcode', label: 'Additive G-code', technology: 'additive', status: PostprocessorStatus.adapterRequired, notes: 'Profil separat pentru firmware și proces; nu este post de frezare.'),
  ];


  /// Returns a concrete emitter only for machine IDs implemented in source.
  /// Catalog entries alone never create a generic/fallback postprocessor.
  static CncPostProcessor? processorFor(String id) {
    switch (id) {
      case 'haas_ds30y':
        return HaasDs30yPostProcessor();
      case 'victor_vturn_a26y_fanuc':
        return VictorFanucPostProcessor();
      default:
        return null;
    }
  }

  static CncPostProcessor requireProcessor(String id) {
    final processor = processorFor(id);
    if (processor == null) {
      throw UnsupportedError(
        'Nu există postprocesor executabil pentru "$id". '
        'Este necesar un adaptor dedicat și validat.',
      );
    }
    return processor;
  }

  static PostprocessorDescriptor? byId(String id) {
    for (final item in all) {
      if (item.id == id) return item;
    }
    return null;
  }
}
