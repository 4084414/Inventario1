import 'package:material_ui/material_ui.dart';
import 'package:intl/date_symbol_data_local.dart';

// Cargamos la información de fechas en español antes de arrancar la aplicación.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('es_ES');
  runApp(const AplicacionInventario());
}

// Aquí se define el idioma, el aspecto general y la pantalla inicial.
class AplicacionInventario extends StatelessWidget {
  const AplicacionInventario({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario',
      debugShowCheckedModeBanner: false,
      locale: const Locale('es', 'ES'),
      supportedLocales: const [Locale('es', 'ES')],
      // Estos delegados traducen los componentes estándar de Material y Flutter.
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF176B58),
          surface: const Color(0xFFF7F8F6),
        ),
        scaffoldBackgroundColor: const Color(0xFFF7F8F6),
        useMaterial3: true,
      ),
      home: const PantallaInventario(),
    );
  }
}

// Datos que guardamos y mostramos para cada producto del inventario.
class Producto {
  const Producto({
    required this.codigo,
    required this.nombre,
    required this.categoria,
    required this.stock,
    required this.precioUnitario,
    required this.stockMinimo,
  });

  // Código que permite distinguir este producto de los demás.
  final String codigo;
  // Nombre que aparece como título de su tarjeta.
  final String nombre;
  // Categoría a la que pertenece.
  final String categoria;
  // Unidades que hay disponibles ahora.
  final int stock;
  // Precio de una unidad del producto.
  final double precioUnitario;
  // Cantidad mínima que se quiere mantener en el almacén.
  final int stockMinimo;
}

// Pantalla que muestra los productos y permite añadirlos o eliminarlos.
class PantallaInventario extends StatefulWidget {
  const PantallaInventario({super.key});

  @override
  State<PantallaInventario> createState() => _PantallaInventarioState();
}

class _PantallaInventarioState extends State<PantallaInventario> {
  // Productos de ejemplo para que la pantalla tenga contenido al abrirse.
  // La lista solo vive en memoria: los cambios se pierden al cerrar la aplicación.
  final List<Producto> _productos = [
    const Producto(
      codigo: 'FR-001',
      nombre: 'Champú fortificante',
      categoria: 'Cuidado capilar',
      stock: 24,
      precioUnitario: 5.90,
      stockMinimo: 8,
    ),
    const Producto(
      codigo: 'FR-002',
      nombre: 'Acondicionador nutritivo',
      categoria: 'Cuidado capilar',
      stock: 6,
      precioUnitario: 4.75,
      stockMinimo: 10,
    ),
    const Producto(
      codigo: 'FR-003',
      nombre: 'Mascarilla reparadora',
      categoria: 'Tratamientos',
      stock: 15,
      precioUnitario: 7.50,
      stockMinimo: 5,
    ),
  ];

  // Abre el formulario y añade el producto cuando se pulsa «Añadir».
  Future<void> _abrirFormulario() async {
    final productoGuardado = await showDialog<Producto>(
      context: context,
      builder: (context) => FormularioProducto(
        // El formulario compara estos códigos para evitar que se repitan.
        codigosExistentes: _productos
            .map((producto) => producto.codigo.toLowerCase())
            .toSet(),
      ),
    );

    // Si se cancela o la pantalla se cierra, no añadimos nada.
    if (!mounted || productoGuardado == null) return;
    setState(() => _productos.add(productoGuardado));
  }

  // Borra el producto seleccionado inmediatamente y actualiza la pantalla.
  void _eliminarProducto(Producto producto) {
    setState(() => _productos.remove(producto));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Mi inventario')),
      // Si no quedan productos mostramos un mensaje; si los hay, pintamos sus tarjetas.
      body: _productos.isEmpty
          ? const Center(child: Text('Aún no hay productos'))
          : ListView.separated(
              padding: const EdgeInsets.all(20),
              itemCount: _productos.length,
              separatorBuilder: (context, index) => const SizedBox(height: 10),
              itemBuilder: (context, indice) {
                final producto = _productos[indice];
                return _TarjetaProducto(
                  producto: producto,
                  alEliminar: () => _eliminarProducto(producto),
                );
              },
            ),
      // El botón abre el formulario para registrar un producto nuevo.
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Añadir producto'),
      ),
    );
  }
}

// Tarjeta con los datos del producto y el botón para borrarlo.
class _TarjetaProducto extends StatelessWidget {
  const _TarjetaProducto({required this.producto, required this.alEliminar});

  final Producto producto;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: EdgeInsets.zero,
      child: ListTile(
        title: Text(producto.nombre),
        subtitle: Text(
          '${producto.codigo} · ${producto.categoria}\n'
          'Stock: ${producto.stock} uds. · '
          'Mínimo: ${producto.stockMinimo} uds. · '
          'Precio: ${producto.precioUnitario.toStringAsFixed(2)} €',
        ),
        isThreeLine: true,
        trailing: IconButton(
          tooltip: 'Eliminar producto',
          onPressed: alEliminar,
          icon: const Icon(Icons.delete_outline),
        ),
      ),
    );
  }
}

class FormularioProducto extends StatefulWidget {
  const FormularioProducto({super.key, required this.codigosExistentes});

  // Códigos actuales del inventario, usados para detectar duplicados.
  final Set<String> codigosExistentes;

  @override
  State<FormularioProducto> createState() => _FormularioProductoState();
}

class _FormularioProductoState extends State<FormularioProducto> {
  // La clave permite validar todos los campos antes de guardar el producto.
  final _claveFormulario = GlobalKey<FormState>();
  // Cada controlador recoge lo que se escribe en su campo correspondiente.
  late final TextEditingController _controladorCodigo;
  late final TextEditingController _controladorNombre;
  late final TextEditingController _controladorCategoria;
  late final TextEditingController _controladorStock;
  late final TextEditingController _controladorPrecio;
  late final TextEditingController _controladorStockMinimo;

  @override
  void initState() {
    super.initState();
    // Al crear el formulario, todos los campos empiezan vacíos.
    _controladorCodigo = TextEditingController();
    _controladorNombre = TextEditingController();
    _controladorCategoria = TextEditingController();
    _controladorStock = TextEditingController();
    _controladorPrecio = TextEditingController();
    _controladorStockMinimo = TextEditingController();
  }

  @override
  void dispose() {
    // Cerramos los controladores al salir para liberar sus recursos.
    _controladorCodigo.dispose();
    _controladorNombre.dispose();
    _controladorCategoria.dispose();
    _controladorStock.dispose();
    _controladorPrecio.dispose();
    _controladorStockMinimo.dispose();
    super.dispose();
  }

  // Valida los campos, crea el producto y lo devuelve a la pantalla anterior.
  void _guardarProducto() {
    if (!_claveFormulario.currentState!.validate()) return;

    // Aceptamos coma o punto para que sea fácil escribir los decimales.
    final precio = double.parse(
      _controladorPrecio.text.trim().replaceAll(',', '.'),
    );
    Navigator.pop(
      context,
      Producto(
        codigo: _controladorCodigo.text.trim(),
        nombre: _controladorNombre.text.trim(),
        categoria: _controladorCategoria.text.trim(),
        stock: int.parse(_controladorStock.text.trim()),
        precioUnitario: precio,
        stockMinimo: int.parse(_controladorStockMinimo.text.trim()),
      ),
    );
  }

  // Los campos de texto no pueden quedarse vacíos.
  String? _validarTexto(String? valor, String campo) {
    if (valor == null || valor.trim().isEmpty) return 'Escribe $campo.';
    return null;
  }

  // El código debe tener contenido y ser distinto a los ya registrados.
  String? _validarCodigo(String? valor) {
    final error = _validarTexto(valor, 'un código');
    if (error != null) return error;
    if (widget.codigosExistentes.contains(valor!.trim().toLowerCase())) {
      return 'Ya existe un producto con ese código.';
    }
    return null;
  }

  // El stock y el mínimo deben ser enteros iguales o mayores que cero.
  String? _validarEntero(String? valor, String campo) {
    final numero = int.tryParse(valor?.trim() ?? '');
    if (numero == null || numero < 0) return 'Indica $campo (0 o más).';
    return null;
  }

  // El precio debe ser un número válido y no puede ser negativo.
  String? _validarPrecio(String? valor) {
    final numero = double.tryParse((valor ?? '').trim().replaceAll(',', '.'));
    if (numero == null || !numero.isFinite || numero < 0) {
      return 'Indica un precio válido (0 o más).';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Añadir producto'),
      content: SizedBox(
        width: 440,
        child: SingleChildScrollView(
          child: Form(
            key: _claveFormulario,
            // Cada campo tiene su etiqueta, icono y regla de validación.
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _campo(
                  controlador: _controladorCodigo,
                  etiqueta: 'Código',
                  icono: Icons.qr_code_2,
                  validador: _validarCodigo,
                ),
                _campo(
                  controlador: _controladorNombre,
                  etiqueta: 'Nombre',
                  icono: Icons.label_outline,
                  validador: (valor) => _validarTexto(valor, 'un nombre'),
                ),
                _campo(
                  controlador: _controladorCategoria,
                  etiqueta: 'Categoría',
                  icono: Icons.category_outlined,
                  validador: (valor) => _validarTexto(valor, 'una categoría'),
                ),
                Row(
                  children: [
                    Expanded(
                      child: _campo(
                        controlador: _controladorStock,
                        etiqueta: 'Stock',
                        icono: Icons.inventory_outlined,
                        tipoTeclado: TextInputType.number,
                        validador: (valor) => _validarEntero(valor, 'el stock'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: _campo(
                        controlador: _controladorStockMinimo,
                        etiqueta: 'Stock mínimo',
                        icono: Icons.warning_amber_outlined,
                        tipoTeclado: TextInputType.number,
                        validador: (valor) =>
                            _validarEntero(valor, 'el stock mínimo'),
                      ),
                    ),
                  ],
                ),
                _campo(
                  controlador: _controladorPrecio,
                  etiqueta: 'Precio unitario (€)',
                  icono: Icons.euro_outlined,
                  tipoTeclado: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  validador: _validarPrecio,
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        // Cancelar cierra el formulario sin añadir ningún producto.
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(onPressed: _guardarProducto, child: const Text('Añadir')),
      ],
    );
  }

  // Crea campos con el mismo diseño y comportamiento.
  Widget _campo({
    required TextEditingController controlador,
    required String etiqueta,
    required IconData icono,
    required String? Function(String?) validador,
    TextInputType? tipoTeclado,
  }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        key: ValueKey(etiqueta),
        controller: controlador,
        keyboardType: tipoTeclado,
        validator: validador,
        decoration: InputDecoration(
          labelText: etiqueta,
          prefixIcon: Icon(icono),
          border: const OutlineInputBorder(),
        ),
      ),
    );
  }
}
