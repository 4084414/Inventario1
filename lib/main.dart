import 'package:material_ui/material_ui.dart';

void main() {
  runApp(const AplicacionInventario());
}

class AplicacionInventario extends StatelessWidget {
  const AplicacionInventario({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Inventario',
      debugShowCheckedModeBanner: false,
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

class Producto {
  const Producto({
    required this.codigo,
    required this.nombre,
    required this.categoria,
    required this.stock,
    required this.precioUnitario,
    required this.stockMinimo,
  });

  final String codigo;
  final String nombre;
  final String categoria;
  final int stock;
  final double precioUnitario;
  final int stockMinimo;
}

class PantallaInventario extends StatefulWidget {
  const PantallaInventario({super.key});

  @override
  State<PantallaInventario> createState() => _PantallaInventarioState();
}

class _PantallaInventarioState extends State<PantallaInventario> {
  // Dejamos unos productos de muestra para que el inventario no aparezca vacío al abrirlo.
  // Por ahora se guardan aquí; al cerrar la app, estos cambios se reinician.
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

  Future<void> _abrirFormulario() async {
    final productoGuardado = await showDialog<Producto>(
      context: context,
      builder: (context) => FormularioProducto(
        codigosExistentes: _productos
            .map((producto) => producto.codigo.toLowerCase())
            .toSet(),
      ),
    );

    if (!mounted || productoGuardado == null) return;
    setState(() => _productos.add(productoGuardado));
  }

  void _eliminarProducto(Producto producto) {
    setState(() => _productos.remove(producto));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi inventario'),
      ),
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
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Añadir producto'),
      ),
    );
  }
}

class _TarjetaProducto extends StatelessWidget {
  const _TarjetaProducto({
    required this.producto,
    required this.alEliminar,
  });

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
  const FormularioProducto({
    super.key,
    required this.codigosExistentes,
  });

  final Set<String> codigosExistentes;

  @override
  State<FormularioProducto> createState() => _FormularioProductoState();
}

class _FormularioProductoState extends State<FormularioProducto> {
  final _claveFormulario = GlobalKey<FormState>();
  // Cada campo tiene su propio controlador para poder cargar y guardar sus valores.
  late final TextEditingController _controladorCodigo;
  late final TextEditingController _controladorNombre;
  late final TextEditingController _controladorCategoria;
  late final TextEditingController _controladorStock;
  late final TextEditingController _controladorPrecio;
  late final TextEditingController _controladorStockMinimo;

  @override
  void initState() {
    super.initState();
    _controladorCodigo = TextEditingController();
    _controladorNombre = TextEditingController();
    _controladorCategoria = TextEditingController();
    _controladorStock = TextEditingController();
    _controladorPrecio = TextEditingController();
    _controladorStockMinimo = TextEditingController();
  }

  @override
  void dispose() {
    // Liberamos los controladores cuando se cierra el formulario.
    _controladorCodigo.dispose();
    _controladorNombre.dispose();
    _controladorCategoria.dispose();
    _controladorStock.dispose();
    _controladorPrecio.dispose();
    _controladorStockMinimo.dispose();
    super.dispose();
  }

  void _guardarProducto() {
    if (!_claveFormulario.currentState!.validate()) return;

    // En español es habitual escribir los decimales con coma; aquí también aceptamos punto.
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

  String? _validarTexto(String? valor, String campo) {
    if (valor == null || valor.trim().isEmpty) return 'Escribe $campo.';
    return null;
  }

  String? _validarCodigo(String? valor) {
    final error = _validarTexto(valor, 'un código');
    if (error != null) return error;
    // No dejamos repetir códigos, porque luego sería difícil distinguir productos.
    if (widget.codigosExistentes.contains(valor!.trim().toLowerCase())) {
      return 'Ya existe un producto con ese código.';
    }
    return null;
  }

  String? _validarEntero(String? valor, String campo) {
    final numero = int.tryParse(valor?.trim() ?? '');
    // Ni las unidades ni el stock mínimo pueden ser negativos.
    if (numero == null || numero < 0) return 'Indica $campo (0 o más).';
    return null;
  }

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
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _guardarProducto,
          child: const Text('Añadir'),
        ),
      ],
    );
  }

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
