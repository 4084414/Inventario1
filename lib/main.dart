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

  String _busqueda = '';

  List<Producto> get _productosVisibles {
    final consulta = _busqueda.trim().toLowerCase();
    if (consulta.isEmpty) return _productos;

    // Buscamos en los tres datos que suelen usarse para encontrar un producto.
    return _productos
        .where(
          (producto) =>
              producto.codigo.toLowerCase().contains(consulta) ||
              producto.nombre.toLowerCase().contains(consulta) ||
              producto.categoria.toLowerCase().contains(consulta),
        )
        .toList();
  }

  int get _productosConStockBajo => _productos
      .where((producto) => producto.stock <= producto.stockMinimo)
      .length;

  Future<void> _abrirFormulario({Producto? producto}) async {
    // Si estamos editando, su propio código sigue siendo válido: solo comparamos
    // con los códigos de los demás productos.
    final codigosExistentes = _productos
        .where((existente) => existente.codigo != producto?.codigo)
        .map((existente) => existente.codigo.toLowerCase())
        .toSet();

    final productoGuardado = await showDialog<Producto>(
      context: context,
      builder: (context) => FormularioProducto(
        producto: producto,
        codigosExistentes: codigosExistentes,
      ),
    );

    // El diálogo puede cerrarse sin guardar; y la pantalla podría haberse cerrado
    // mientras tanto, así que solo actualizamos si todavía sigue en pie.
    if (!mounted || productoGuardado == null) return;

    setState(() {
      if (producto == null) {
        _productos.add(productoGuardado);
      } else {
        final indice = _productos.indexOf(producto);
        _productos[indice] = productoGuardado;
      }
    });
  }

  Future<void> _eliminarProducto(Producto producto) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar producto'),
        content: Text('¿Quieres eliminar "${producto.nombre}" del inventario?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    // Así evitamos borrar algo por un toque accidental en el menú.
    if (confirmar != true || !mounted) return;
    setState(() => _productos.remove(producto));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('${producto.nombre} se eliminó del inventario.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final productosVisibles = _productosVisibles;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Mi inventario',
          style: TextStyle(fontWeight: FontWeight.w700),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: Icon(
              Icons.inventory_2_outlined,
              color: Theme.of(context).colorScheme.primary,
            ),
          ),
        ],
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 12, 20, 18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Control de productos',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Consulta y mantén al día las existencias de tu almacén.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: Theme.of(context).colorScheme.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 18),
                    _ResumenInventario(
                      totalProductos: _productos.length,
                      stockBajo: _productosConStockBajo,
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      onChanged: (valor) => setState(() => _busqueda = valor),
                      decoration: InputDecoration(
                        hintText: 'Buscar por código, nombre o categoría',
                        prefixIcon: const Icon(Icons.search),
                        filled: true,
                        fillColor: Theme.of(context).colorScheme.surface,
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(14),
                          borderSide: BorderSide.none,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: productosVisibles.isEmpty
                    ? _EstadoVacio(hayProductos: _productos.isNotEmpty)
                    : ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
                        itemCount: productosVisibles.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 10),
                        itemBuilder: (context, indice) {
                          final producto = productosVisibles[indice];
                          return _TarjetaProducto(
                            producto: producto,
                            alEditar: () =>
                                _abrirFormulario(producto: producto),
                            alEliminar: () => _eliminarProducto(producto),
                          );
                        },
                      ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _abrirFormulario(),
        icon: const Icon(Icons.add),
        label: const Text('Añadir producto'),
      ),
    );
  }
}

class _ResumenInventario extends StatelessWidget {
  const _ResumenInventario({
    required this.totalProductos,
    required this.stockBajo,
  });

  final int totalProductos;
  final int stockBajo;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;

    return Row(
      children: [
        Expanded(
          child: _DatoResumen(
            icono: Icons.inventory_2_outlined,
            etiqueta: 'Productos',
            valor: '$totalProductos',
            color: color.primary,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: _DatoResumen(
            icono: Icons.warning_amber_rounded,
            etiqueta: 'Stock bajo',
            valor: '$stockBajo',
            color: stockBajo > 0 ? color.error : color.primary,
          ),
        ),
      ],
    );
  }
}

class _DatoResumen extends StatelessWidget {
  const _DatoResumen({
    required this.icono,
    required this.etiqueta,
    required this.valor,
    required this.color,
  });

  final IconData icono;
  final String etiqueta;
  final String valor;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: Row(
        children: [
          Icon(icono, color: color),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(etiqueta, style: Theme.of(context).textTheme.bodySmall),
                Text(
                  valor,
                  style: Theme.of(context).textTheme.titleLarge
                      ?.copyWith(fontWeight: FontWeight.w700),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _TarjetaProducto extends StatelessWidget {
  const _TarjetaProducto({
    required this.producto,
    required this.alEditar,
    required this.alEliminar,
  });

  final Producto producto;
  final VoidCallback alEditar;
  final VoidCallback alEliminar;

  @override
  Widget build(BuildContext context) {
    final color = Theme.of(context).colorScheme;
    // Llegar justo al mínimo ya es una señal para revisar las existencias.
    final stockBajo = producto.stock <= producto.stockMinimo;

    return Card(
      margin: EdgeInsets.zero,
      color: color.surface,
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: color.outlineVariant),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        producto.nombre,
                        style: Theme.of(context).textTheme.titleMedium
                            ?.copyWith(fontWeight: FontWeight.w700),
                      ),
                      if (stockBajo)
                        DecoratedBox(
                          decoration: BoxDecoration(
                            color: color.errorContainer,
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            child: Text(
                              'Stock bajo',
                              style: TextStyle(
                                color: color.onErrorContainer,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: 5),
                  Text(
                    '${producto.codigo} · ${producto.categoria}',
                    style: Theme.of(context).textTheme.bodySmall
                        ?.copyWith(color: color.onSurfaceVariant),
                  ),
                  const SizedBox(height: 12),
                  Wrap(
                    spacing: 18,
                    runSpacing: 6,
                    children: [
                      _DetalleProducto(
                        etiqueta: 'Stock',
                        valor: '${producto.stock} uds.',
                      ),
                      _DetalleProducto(
                        etiqueta: 'Mínimo',
                        valor: '${producto.stockMinimo} uds.',
                      ),
                      _DetalleProducto(
                        etiqueta: 'Precio unitario',
                        valor:
                            '${producto.precioUnitario.toStringAsFixed(2)} €',
                      ),
                    ],
                  ),
                ],
              ),
            ),
            PopupMenuButton<String>(
              tooltip: 'Acciones del producto',
              onSelected: (accion) {
                if (accion == 'editar') alEditar();
                if (accion == 'eliminar') alEliminar();
              },
              itemBuilder: (context) => const [
                PopupMenuItem(
                  value: 'editar',
                  child: ListTile(
                    leading: Icon(Icons.edit_outlined),
                    title: Text('Editar'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'eliminar',
                  child: ListTile(
                    leading: Icon(Icons.delete_outline),
                    title: Text('Eliminar'),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DetalleProducto extends StatelessWidget {
  const _DetalleProducto({required this.etiqueta, required this.valor});

  final String etiqueta;
  final String valor;

  @override
  Widget build(BuildContext context) {
    return Text.rich(
      TextSpan(
        style: Theme.of(context).textTheme.bodySmall,
        children: [
          TextSpan(
            text: '$etiqueta: ',
            style: TextStyle(
              color: Theme.of(context).colorScheme.onSurfaceVariant,
            ),
          ),
          TextSpan(
            text: valor,
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _EstadoVacio extends StatelessWidget {
  const _EstadoVacio({required this.hayProductos});

  final bool hayProductos;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              hayProductos ? Icons.search_off : Icons.inventory_2_outlined,
              size: 44,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 12),
            Text(
              hayProductos
                  ? 'No encontramos productos'
                  : 'Aún no hay productos',
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(
              hayProductos
                  ? 'Prueba con otro código, nombre o categoría.'
                  : 'Añade el primero para empezar a llevar el control.',
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class FormularioProducto extends StatefulWidget {
  const FormularioProducto({
    super.key,
    this.producto,
    required this.codigosExistentes,
  });

  final Producto? producto;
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
    final producto = widget.producto;
    _controladorCodigo = TextEditingController(text: producto?.codigo ?? '');
    _controladorNombre = TextEditingController(text: producto?.nombre ?? '');
    _controladorCategoria = TextEditingController(
      text: producto?.categoria ?? '',
    );
    _controladorStock = TextEditingController(
      text: producto?.stock.toString() ?? '',
    );
    _controladorPrecio = TextEditingController(
      text: producto?.precioUnitario.toStringAsFixed(2) ?? '',
    );
    _controladorStockMinimo = TextEditingController(
      text: producto?.stockMinimo.toString() ?? '',
    );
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
    final esEdicion = widget.producto != null;

    return AlertDialog(
      title: Text(esEdicion ? 'Editar producto' : 'Añadir producto'),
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
          child: Text(esEdicion ? 'Guardar cambios' : 'Añadir'),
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
