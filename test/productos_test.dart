import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:biophysique/data/auth_repository.dart';
import 'package:biophysique/data/producto_repository.dart';
import 'package:biophysique/data/producto_repository_local.dart';
import 'package:biophysique/features/auth/auth_service.dart';
import 'package:biophysique/features/carrito/carrito.dart';
import 'package:biophysique/features/catalogo/catalogo_screen.dart';
import 'package:biophysique/models/usuario.dart';
import 'package:biophysique/models/producto.dart';

class SesionPrueba implements AuthRepository {
  SesionPrueba(this.admin);
  final bool admin;
  @override
  Future<Usuario?> obtenerSesionActual() async => Usuario(
    uid: 'prueba',
    nombre: 'Prueba',
    correo: 'prueba@example.com',
    esAdministrador: admin,
  );
  @override
  Future<void> cerrarSesion() async {}
  @override
  Future<Usuario> iniciarSesion({
    required String correo,
    required String contrasena,
  }) async => (await obtenerSesionActual())!;
  @override
  Future<Usuario> registrar({
    required String nombre,
    required String correo,
    required String contrasena,
  }) => throw UnimplementedError();
}

void main() {
  test(
    'Lee documentos antiguos con categoria y conserva el formato actual',
    () {
      final datos = <String, dynamic>{
        'nombre': 'NeoLifeShake',
        'descripcion': 'Batido nutricional',
        'funcion': 'Complementar la alimentación',
        'propiedades': 'Nutrientes',
        'precio': 450,
        'imagen': 'img/productos/neolifeshake.png',
        'categoria': 'Digestion',
      };
      final antiguo = Producto.fromMap('firebase-id', datos);
      expect(antiguo.categorias, ['Digestión']);
      expect(antiguo.precio, 450.0);
      expect(antiguo.clave, 'firebase-id');
      expect(Producto.fromMap(antiguo.clave, antiguo.toMap()).categorias, [
        'Digestión',
      ]);
      expect(
        Producto.fromMap('actual', {
          ...datos,
          'categorias': ['Defensas', 'Relajación'],
        }).categorias,
        ['Defensas', 'Relajación'],
      );
      expect(
        Producto.fromMap(
          'sin-categoria',
          {...datos}..remove('categoria'),
        ).categorias,
        isEmpty,
      );
    },
  );

  test(
    'Editar conserva identidad y eliminar no modifica la lista inicial',
    () async {
      final repo = ProductoRepositoryLocal();
      final iniciales = await repo.obtenerProductos();
      final primero = iniciales.first;
      final editado = Producto.fromMap(primero.clave, {
        ...primero.toMap(),
        'nombre': 'Nuevo nombre',
      });
      await repo.editarProducto(editado);
      expect((await repo.obtenerProductos()).first.nombre, 'Nuevo nombre');
      final carrito = Carrito()
        ..agregar(primero)
        ..agregar(editado);
      expect(carrito.items.length, 1);
      await repo.eliminarProducto(editado);
      expect(
        (await repo.obtenerProductos()).any((p) => p.clave == primero.clave),
        false,
      );
      await repo.agregarProducto(editado);
      expect((await repo.obtenerProductos()).length, iniciales.length);
      expect(
        (await ProductoRepositoryLocal().obtenerProductos()).first.nombre,
        primero.nombre,
      );
    },
  );

  for (final admin in [false, true]) {
    testWidgets('Catálogo con permisos administrador: $admin', (tester) async {
      await tester.binding.setSurfaceSize(const Size(1000, 1600));
      addTearDown(() => tester.binding.setSurfaceSize(null));
      final repo = ProductoRepositoryLocal();
      await tester.pumpWidget(
        MultiProvider(
          providers: [
            Provider<ProductoRepository>.value(value: repo),
            ChangeNotifierProvider(
              create: (_) => AuthService(SesionPrueba(admin)),
            ),
            ChangeNotifierProvider(create: (_) => Carrito()),
          ],
          child: const MaterialApp(home: CatalogoScreen()),
        ),
      );
      await tester.pumpAndSettle();
      expect(
        find.text('Añadir producto'),
        admin ? findsOneWidget : findsNothing,
      );
      expect(
        find.byTooltip('Editar producto'),
        admin ? findsWidgets : findsNothing,
      );
      if (admin) {
        await tester.tap(find.text('Añadir producto'));
        await tester.pumpAndSettle();
        final campos = find.byType(TextFormField);
        for (var i = 0; i < 4; i++) {
          await tester.enterText(campos.at(i), 'Producto de prueba');
        }
        await tester.enterText(campos.at(4), '-1');
        await tester.ensureVisible(find.text('Guardar producto'));
        await tester.tap(find.text('Guardar producto'));
        await tester.pumpAndSettle();
        expect(find.text('Ingresa un precio mayor que cero'), findsOneWidget);
        await tester.enterText(campos.at(4), '125,50');
        await tester.ensureVisible(find.text('Guardar producto'));
        await tester.tap(find.text('Guardar producto'));
        await tester.pumpAndSettle();
        expect((await repo.obtenerProductos()).last.precio, 125.5);
        expect(find.text('Producto guardado'), findsOneWidget);
        await tester.enterText(
          find.byType(TextField).first,
          'Producto de prueba',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Editar producto'));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byType(TextFormField).first,
          'Producto editado',
        );
        await tester.tap(find.text('Guardar producto'));
        await tester.pumpAndSettle();
        expect((await repo.obtenerProductos()).last.nombre, 'Producto editado');
        await tester.enterText(
          find.byType(TextField).first,
          'Producto editado',
        );
        await tester.pumpAndSettle();
        await tester.tap(find.text('Ver detalles'));
        await tester.pumpAndSettle();
        await tester.tap(find.byTooltip('Editar producto'));
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(TextFormField).at(4), '200');
        await tester.ensureVisible(find.text('Guardar producto'));
        await tester.tap(find.text('Guardar producto'));
        await tester.pumpAndSettle();
        expect(find.text(r'$200.00 MXN'), findsOneWidget);
        expect((await repo.obtenerProductos()).last.precio, 200);
        await tester.tap(find.byTooltip('Eliminar producto'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Cancelar'));
        await tester.pumpAndSettle();
        expect((await repo.obtenerProductos()).last.nombre, 'Producto editado');
        await tester.tap(find.byTooltip('Eliminar producto'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Eliminar'));
        await tester.pumpAndSettle();
        expect(
          (await repo.obtenerProductos()).any(
            (p) => p.nombre == 'Producto editado',
          ),
          false,
        );
        expect(find.text('Producto eliminado'), findsOneWidget);
        expect(find.byType(CatalogoScreen), findsOneWidget);
        expect(find.text('No se encontraron productos'), findsOneWidget);
      }
    });
  }
}
