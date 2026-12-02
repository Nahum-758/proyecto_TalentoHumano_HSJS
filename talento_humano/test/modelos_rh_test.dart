import 'dart:convert';

import 'package:archive/archive.dart' as zip;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:talento_humano/src/core/exportar_reporte.dart';
import 'package:talento_humano/src/core/talento_humano_store.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
    TalentoHumanoStore.instance.reiniciarParaPruebas();
  });

  group('Empleado', () {
    test('calcularAntiguedad cuenta años completos', () {
      final e = Empleado(
        id: 'e1',
        nombre: 'Ana',
        puesto: 'Operativo',
        fechaIngreso: DateTime(2020, 6, 15),
      );
      expect(e.calcularAntiguedad(DateTime(2026, 6, 14)), 5);
      expect(e.calcularAntiguedad(DateTime(2026, 6, 15)), 6);
      expect(e.calcularAntiguedad(DateTime(2019, 1, 1)), 0);
    });

    test('estadoLaboral es BAJA cuando no está activo', () {
      final e = Empleado(
        id: 'e1',
        nombre: 'Ana',
        puesto: 'Operativo',
        fechaIngreso: DateTime(2020),
        activo: false,
        estadoLaboral: EstadoLaboral.incapacidad,
      );
      expect(e.estadoLaboral, EstadoLaboral.baja);
      final reactivado = e.copyWith(activo: true, fechaBaja: null);
      expect(reactivado.estadoLaboral, EstadoLaboral.activo);
    });

    test('toMap / fromMap conserva los campos nuevos', () {
      final e = Empleado(
        id: 'e1',
        numeroEmpleado: 'E0007',
        nombre: 'Ana',
        puesto: 'Enfermera',
        puestoId: 'pue_1',
        departamentoId: 'dep_1',
        estadoLaboral: EstadoLaboral.vacaciones,
        fechaIngreso: DateTime(2020),
      );
      final copia = Empleado.fromMap(e.toMap());
      expect(copia.numeroEmpleado, 'E0007');
      expect(copia.puestoId, 'pue_1');
      expect(copia.departamentoId, 'dep_1');
      expect(copia.estadoLaboral, EstadoLaboral.vacaciones);
    });

    test('copyWith puede limpiar el departamento', () {
      final e = Empleado(
        id: 'e1',
        nombre: 'Ana',
        puesto: 'X',
        departamentoId: 'dep_1',
        fechaIngreso: DateTime(2020),
      );
      expect(e.copyWith(departamentoId: null).departamentoId, isNull);
      expect(e.copyWith(nombre: 'Bea').departamentoId, 'dep_1');
    });
  });

  group('CalendarioLaboral', () {
    test('días hábiles excluyen fines de semana y festivos', () {
      final cal = CalendarioLaboral([
        DiaCalendario(
          id: 'd1',
          fecha: DateTime(2026, 12, 25),
          descripcion: 'Navidad',
        ),
      ]);
      // 21 al 27 de diciembre de 2026: 5 días entre semana, menos Navidad.
      expect(
        cal.diasHabilesEntre(DateTime(2026, 12, 21), DateTime(2026, 12, 27)),
        4,
      );
      expect(cal.esDiaHabil(DateTime(2026, 12, 26)), isFalse); // sábado
    });
  });

  group('TalentoHumanoStore', () {
    test('asigna número de empleado consecutivo', () async {
      final store = TalentoHumanoStore.instance;
      await store.guardarEmpleado(
        Empleado(id: 'a', nombre: 'A', puesto: 'X', fechaIngreso: DateTime(2020)),
      );
      await store.guardarEmpleado(
        Empleado(id: 'b', nombre: 'B', puesto: 'X', fechaIngreso: DateTime(2021)),
      );
      expect(store.buscarEmpleadoPorId('a')!.numeroEmpleado, 'E0001');
      expect(store.buscarEmpleadoPorId('b')!.numeroEmpleado, 'E0002');
    });

    test('no elimina un departamento con colaboradores', () async {
      final store = TalentoHumanoStore.instance;
      await store.crearDepartamento('Enfermería');
      final dep = store.departamentos.first;
      await store.guardarEmpleado(
        Empleado(
          id: 'a',
          nombre: 'A',
          puesto: 'X',
          departamentoId: dep.id,
          fechaIngreso: DateTime(2020),
        ),
      );
      expect(await store.eliminarDepartamento(dep.id), isNotNull);
      expect(store.departamentos, hasLength(1));
    });

    test('autorizar una solicitud notifica al empleado', () async {
      final store = TalentoHumanoStore.instance;
      await store.guardarEmpleado(
        Empleado(id: 'a', nombre: 'Ana', puesto: 'X', fechaIngreso: DateTime(2020)),
      );
      await store.crearSolicitud(
        SolicitudPermiso(
          id: 's1',
          idEmpleado: 'a',
          nombreEmpleado: 'Ana',
          tipo: 'Vacaciones',
          motivo: '',
          diasSolicitados: 2,
        ),
      );
      expect(store.noLeidasDe(null), 1); // RH recibe aviso
      await store.actualizarEstatusSolicitud('s1', 'AUTORIZADA');
      expect(store.noLeidasDe('a'), 1);
      expect(store.buscarEmpleadoPorId('a')!.diasVacacionesUsados, 2);
      await store.marcarTodasLeidas('a');
      expect(store.noLeidasDe('a'), 0);
    });

    test('no autoriza más días de cumpleaños de los disponibles', () async {
      final store = TalentoHumanoStore.instance;
      await store.guardarEmpleado(
        Empleado(id: 'a', nombre: 'Ana', puesto: 'X', fechaIngreso: DateTime(2020)),
      );
      expect(
        store.buscarEmpleadoPorId('a')!.saldoDisponiblePara('Día de cumpleaños'),
        1,
      );
      await store.crearSolicitud(
        SolicitudPermiso(
          id: 's2',
          idEmpleado: 'a',
          nombreEmpleado: 'Ana',
          tipo: 'Día de cumpleaños',
          motivo: '',
          diasSolicitados: 2,
        ),
      );
      final error = await store.actualizarEstatusSolicitud('s2', 'AUTORIZADA');
      expect(error, isNotNull);
      expect(store.solicitudes.first.estatus, 'PENDIENTE');
      expect(store.buscarEmpleadoPorId('a')!.diaCumpleanosUsados, 0);
    });

    test('genera reporte de plantilla', () async {
      final store = TalentoHumanoStore.instance;
      await store.guardarEmpleado(
        Empleado(id: 'a', nombre: 'Ana', puesto: 'X', fechaIngreso: DateTime(2020)),
      );
      final rep = await store.generarReporte(TiposReporte.plantilla);
      expect(rep.descripcion, contains('Colaboradores activos: 1'));
      expect(store.reportes, hasLength(1));
    });
  });

  group('Exportar reportes', () {
    const doc = DocumentoReporte(
      titulo: 'Reporte: Plantilla activa',
      encabezado: ['Hospital San José Satélite - Talento Humano'],
      tabla: TablaReporte(
        resumen: ['Colaboradores activos: 1'],
        columnas: ['No.', 'Nombre', 'Puesto', 'Departamento', 'Estado'],
        filas: [
          ['E0001', 'José Núñez & <Co>', 'Enfermero', 'Enfermería', 'Activo'],
        ],
      ),
    );

    String leer(List<int> bytes, String ruta) {
      final archivo = zip.ZipDecoder().decodeBytes(bytes).findFile(ruta);
      expect(archivo, isNotNull, reason: 'falta $ruta');
      return utf8.decode(archivo!.content as List<int>);
    }

    test('Excel (.xlsx) trae la tabla con caracteres escapados', () {
      final bytes = ExportadorReporte.generarXlsx(doc);
      final hoja = leer(bytes, 'xl/worksheets/sheet1.xml');
      expect(hoja, contains('José Núñez &amp; &lt;Co&gt;'));
      expect(hoja, contains('Enfermería'));
      leer(bytes, '[Content_Types].xml');
      leer(bytes, 'xl/workbook.xml');
    });

    test('Word (.docx) trae título y tabla', () {
      final bytes = ExportadorReporte.generarDocx(doc);
      final xml = leer(bytes, 'word/document.xml');
      expect(xml, contains('Reporte: Plantilla activa'));
      expect(xml, contains('<w:tbl>'));
      expect(xml, contains('w:orient="landscape"'));
    });

    test('PDF se genera', () async {
      final bytes = await ExportadorReporte.generarPdf(doc);
      expect(ascii.decode(bytes.sublist(0, 4)), '%PDF');
    });

    test('la tabla se guarda y se recupera en JSON', () {
      final r = Reporte(
        id: 'r1',
        tipoReporte: TiposReporte.plantilla,
        descripcion: doc.tabla.aTexto(),
        tabla: doc.tabla,
      );
      final copia = Reporte.fromMap(jsonDecode(jsonEncode(r.toMap())));
      expect(copia.tabla!.filas.first[1], 'José Núñez & <Co>');
    });
  });

  group('Seguridad de cuentas', () {
    test('la cuenta ya no guarda ni envía contraseñas', () {
      final c = UsuarioCuenta.fromMap({
        'id': 'u1',
        'correo': 'ana@x.com',
        'password': 'secreta',
        'rol': 'empleado',
        'empleado_id': 'e1',
      });
      expect(c.toMap().containsKey('password'), isFalse);
      expect(c.activada, isFalse);
      final activa = UsuarioCuenta.fromMap({
        'id': 'u1',
        'correo': 'ana@x.com',
        'rol': 'empleado',
        'auth_id': '00000000-0000-0000-0000-000000000001',
      });
      expect(activa.activada, isTrue);
    });

    test('sin conexión no inicia sesión y explica el motivo', () async {
      final store = TalentoHumanoStore.instance;
      expect(store.haySesion, isFalse);
      final rol = await store.iniciarSesion(correo: 'a@b.com', password: 'x');
      expect(rol, isNull);
      expect(store.ultimoError, isNotNull);
    });

    test('si la cuenta no se puede crear, el empleado sí se guarda', () async {
      final store = TalentoHumanoStore.instance;
      final error = await store.guardarEmpleado(
        Empleado(id: 'a', nombre: 'Ana', puesto: 'X', fechaIngreso: DateTime(2020)),
        correo: 'ana@x.com',
        password: '123456',
      );
      expect(error, isNotNull);
      expect(store.buscarEmpleadoPorId('a'), isNotNull);
    });

    test('cerrar sesión borra los datos del teléfono', () async {
      final store = TalentoHumanoStore.instance;
      await store.guardarEmpleado(
        Empleado(id: 'a', nombre: 'Ana', puesto: 'X', fechaIngreso: DateTime(2020)),
      );
      await store.cerrarSesion();
      expect(store.empleadosActivos, isEmpty);
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getString('hsjs_empleados_v1'), isNull);
    });
  });
}
