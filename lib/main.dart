// ============================================================
//  Sakura Calc 🌸  —  Calculadora con temática anime
//  Hecha solo con widgets básicos de Flutter y lenguaje Dart.
// ============================================================

import 'package:material_ui/material_ui.dart';

// Punto de entrada: Flutter empieza a ejecutar desde aquí.
void main() {
  runApp(const CalculadoraApp());
}

// ------------------------------------------------------------
// Paleta de colores (inspirada en un cielo nocturno con flores de cerezo)
// ------------------------------------------------------------
const Color colorFondoArriba = Color(0xFF2B1B4F); // morado noche
const Color colorFondoAbajo = Color(0xFF120A24); // casi negro
const Color colorSakura = Color(0xFFFF8FB1); // rosa sakura
const Color colorSakuraFuerte = Color(0xFFFF5C8D); // rosa intenso
const Color colorLavanda = Color(0xFFC7B6FF); // lavanda pastel
const Color colorTarjeta = Color(0x1AFFFFFF); // blanco al 10 % (efecto cristal)

// ------------------------------------------------------------
// 1. La aplicación (widget raíz)
// ------------------------------------------------------------
class CalculadoraApp extends StatelessWidget {
  const CalculadoraApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      title: 'Sakura Calc',
      debugShowCheckedModeBanner: false, // quita la etiqueta "DEBUG"
      home: CalculadoraPage(),
    );
  }
}

// ------------------------------------------------------------
// 2. La pantalla de la calculadora
//    Es un StatefulWidget porque lo que se muestra CAMBIA
//    cada vez que el usuario toca un botón.
// ------------------------------------------------------------
class CalculadoraPage extends StatefulWidget {
  const CalculadoraPage({super.key});

  @override
  State<CalculadoraPage> createState() => _CalculadoraPageState();
}

class _CalculadoraPageState extends State<CalculadoraPage> {
  // ---------- Variables de estado ----------
  String pantalla = '0'; // número grande que se ve
  String operacion = ''; // texto pequeño de arriba, ej: "7 × 8 ="
  double? primerNumero; // número guardado antes de elegir operador
  String? operador; // '+', '−', '×' o '÷'
  bool empezarNuevoNumero = false; // ¿el siguiente dígito borra la pantalla?
  String mascota = '(◕‿◕✿)'; // carita (kaomoji) que reacciona

  // ---------- Lógica ----------

  /// Se llama al tocar un número del 0 al 9.
  void presionarNumero(String digito) {
    setState(() {
      if (empezarNuevoNumero || pantalla == '0' || pantalla == 'Error') {
        pantalla = digito;
        empezarNuevoNumero = false;
      } else if (pantalla.length < 12) {
        pantalla = pantalla + digito;
      }
      mascota = '(｡•̀ᴗ-)✧';
    });
  }

  /// Se llama al tocar el punto decimal.
  void presionarPunto() {
    setState(() {
      if (empezarNuevoNumero || pantalla == 'Error') {
        pantalla = '0.';
        empezarNuevoNumero = false;
      } else if (!pantalla.contains('.')) {
        pantalla = '$pantalla.';
      }
    });
  }

  /// Se llama al tocar +, −, × o ÷.
  void presionarOperador(String nuevoOperador) {
    if (pantalla == 'Error') return;

    setState(() {
      // Si ya había una cuenta pendiente (ej: 2 + 3 y luego ×),
      // primero resolvemos 2 + 3.
      if (operador != null && !empezarNuevoNumero) {
        final double? resultado =
            operar(primerNumero!, double.parse(pantalla), operador!);
        if (resultado == null) {
          ponerError();
          return;
        }
        pantalla = formatear(resultado);
      }

      primerNumero = double.parse(pantalla);
      operador = nuevoOperador;
      operacion = '$pantalla $nuevoOperador';
      empezarNuevoNumero = true;
      mascota = '(•̀ᴗ•́)و';
    });
  }

  /// Se llama al tocar "=".
  void presionarIgual() {
    if (operador == null || primerNumero == null || pantalla == 'Error') {
      return;
    }

    setState(() {
      final double segundoNumero = double.parse(pantalla);
      final double? resultado = operar(primerNumero!, segundoNumero, operador!);

      if (resultado == null) {
        ponerError();
        return;
      }

      operacion = '${formatear(primerNumero!)} $operador $pantalla =';
      pantalla = formatear(resultado);
      primerNumero = null;
      operador = null;
      empezarNuevoNumero = true;
      mascota = '＼(＾▽＾)／';
    });
  }

  /// "AC": borra todo y vuelve al inicio.
  void borrarTodo() {
    setState(() {
      pantalla = '0';
      operacion = '';
      primerNumero = null;
      operador = null;
      empezarNuevoNumero = false;
      mascota = '(◕‿◕✿)';
    });
  }

  /// "±": cambia el signo del número en pantalla.
  void cambiarSigno() {
    if (pantalla == '0' || pantalla == 'Error') return;
    setState(() {
      if (pantalla.startsWith('-')) {
        pantalla = pantalla.substring(1);
      } else {
        pantalla = '-$pantalla';
      }
    });
  }

  /// "%": divide el número en pantalla entre 100.
  void porcentaje() {
    if (pantalla == 'Error') return;
    setState(() {
      pantalla = formatear(double.parse(pantalla) / 100);
      empezarNuevoNumero = true;
    });
  }

  /// Hace la cuenta. Devuelve null si no se puede (dividir entre cero).
  double? operar(double a, double b, String op) {
    switch (op) {
      case '+':
        return a + b;
      case '−':
        return a - b;
      case '×':
        return a * b;
      case '÷':
        if (b == 0) return null;
        return a / b;
    }
    return null;
  }

  /// Deja la calculadora en estado de error.
  /// (Se usa dentro de un setState, por eso no llama a setState).
  void ponerError() {
    pantalla = 'Error';
    operacion = 'No se puede dividir entre 0';
    primerNumero = null;
    operador = null;
    empezarNuevoNumero = true;
    mascota = '(╥﹏╥)';
  }

  /// Convierte un número a texto bonito:
  /// 5.0 → "5"   |   2.50000 → "2.5"
  String formatear(double numero) {
    if (numero.abs() >= 1e12) {
      return numero.toStringAsExponential(4);
    }
    if (numero == numero.roundToDouble()) {
      return numero.toInt().toString();
    }
    String texto = numero.toStringAsFixed(8);
    // Quitamos los ceros sobrantes del final.
    while (texto.endsWith('0')) {
      texto = texto.substring(0, texto.length - 1);
    }
    return texto;
  }

  // ---------- Interfaz (lo que se dibuja) ----------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // Container con degradado para el fondo de toda la pantalla
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [colorFondoArriba, colorFondoAbajo],
          ),
        ),
        // SafeArea evita la barra de estado y el "notch" del teléfono
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                construirEncabezado(),
                const SizedBox(height: 16),
                Expanded(flex: 2, child: construirPantalla()),
                const SizedBox(height: 16),
                Expanded(flex: 5, child: construirTeclado()),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Título de la app.
  Widget construirEncabezado() {
    return Row(
      children: [
        Container(
          width: 44,
          height: 44,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: colorSakura.withValues(alpha: 0.2),
            shape: BoxShape.circle,
          ),
          child: const Text('🌸', style: TextStyle(fontSize: 22)),
        ),
        const SizedBox(width: 12),
        const Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Sakura Calc',
              style: TextStyle(
                color: Colors.white,
                fontSize: 20,
                fontWeight: FontWeight.bold,
                letterSpacing: 1,
              ),
            ),
            Text(
              'Calculadora anime ✿',
              style: TextStyle(color: colorLavanda, fontSize: 12),
            ),
          ],
        ),
      ],
    );
  }

  /// Tarjeta donde se ven la mascota, la operación y el resultado.
  Widget construirPantalla() {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: colorTarjeta,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: colorSakura.withValues(alpha: 0.3)),
      ),
      // Stack permite poner widgets UNOS ENCIMA DE OTROS
      child: Stack(
        children: [
          // Pétalos decorativos (semitransparentes, al fondo)
          const Positioned(
            left: 0,
            bottom: 0,
            child: Opacity(
              opacity: 0.25,
              child: Text('🌸', style: TextStyle(fontSize: 40)),
            ),
          ),
          const Positioned(
            left: 50,
            bottom: 34,
            child: Opacity(
              opacity: 0.15,
              child: Text('🌸', style: TextStyle(fontSize: 22)),
            ),
          ),

          // Contenido principal, alineado a la derecha
          Column(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              // Mascota kaomoji
              Text(
                mascota,
                style: const TextStyle(color: colorSakura, fontSize: 20),
              ),
              const Spacer(), // empuja lo siguiente hacia abajo
              // Operación en curso (texto pequeño)
              Text(
                operacion,
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.6),
                  fontSize: 18,
                ),
              ),
              const SizedBox(height: 4),
              // Resultado grande. Flexible + FittedBox lo encogen si no cabe
              // (por ejemplo, números muy largos o pantallas pequeñas).
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    pantalla,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 56,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  /// El teclado: una columna con 5 filas de botones.
  Widget construirTeclado() {
    return Column(
      children: [
        construirFila([
          botonFuncion('AC', borrarTodo),
          botonFuncion('±', cambiarSigno),
          botonFuncion('%', porcentaje),
          botonOperador('÷'),
        ]),
        construirFila([
          botonNumero('7'),
          botonNumero('8'),
          botonNumero('9'),
          botonOperador('×'),
        ]),
        construirFila([
          botonNumero('4'),
          botonNumero('5'),
          botonNumero('6'),
          botonOperador('−'),
        ]),
        construirFila([
          botonNumero('1'),
          botonNumero('2'),
          botonNumero('3'),
          botonOperador('+'),
        ]),
        construirFila([
          botonNumero('0', flex: 2), // el 0 ocupa el doble de ancho
          BotonCalculadora(
            texto: '.',
            colorFondo: colorTarjeta,
            colorTexto: Colors.white,
            alPresionar: presionarPunto,
          ),
          BotonCalculadora(
            texto: '=',
            colorFondo: colorSakuraFuerte,
            colorTexto: Colors.white,
            alPresionar: presionarIgual,
          ),
        ]),
      ],
    );
  }

  /// Una fila que estira sus botones para llenar el espacio.
  Widget construirFila(List<Widget> botones) {
    return Expanded(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: botones,
      ),
    );
  }

  // Pequeños "atajos" para crear cada tipo de botón con su estilo.

  Widget botonNumero(String numero, {int flex = 1}) {
    return BotonCalculadora(
      texto: numero,
      colorFondo: colorTarjeta,
      colorTexto: Colors.white,
      flex: flex,
      alPresionar: () => presionarNumero(numero),
    );
  }

  Widget botonFuncion(String texto, VoidCallback accion) {
    return BotonCalculadora(
      texto: texto,
      colorFondo: colorLavanda,
      colorTexto: colorFondoAbajo,
      alPresionar: accion,
    );
  }

  Widget botonOperador(String simbolo) {
    // Si este operador está elegido, lo resaltamos invirtiendo colores.
    final bool seleccionado = operador == simbolo && empezarNuevoNumero;
    return BotonCalculadora(
      texto: simbolo,
      colorFondo: seleccionado ? Colors.white : colorSakura,
      colorTexto: seleccionado ? colorSakuraFuerte : Colors.white,
      alPresionar: () => presionarOperador(simbolo),
    );
  }
}

// ------------------------------------------------------------
// 3. Botón reutilizable
//    Un StatelessWidget: solo dibuja lo que le pasan, no guarda estado.
// ------------------------------------------------------------
class BotonCalculadora extends StatelessWidget {
  final String texto;
  final Color colorFondo;
  final Color colorTexto;
  final VoidCallback alPresionar;
  final int flex;

  const BotonCalculadora({
    super.key,
    required this.texto,
    required this.colorFondo,
    required this.colorTexto,
    required this.alPresionar,
    this.flex = 1,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      flex: flex,
      child: Padding(
        padding: const EdgeInsets.all(6),
        // Material + InkWell = botón con efecto de "onda" al tocarlo
        child: Material(
          color: colorFondo,
          borderRadius: BorderRadius.circular(24),
          child: InkWell(
            borderRadius: BorderRadius.circular(24),
            onTap: alPresionar,
            child: Center(
              child: Text(
                texto,
                style: TextStyle(
                  color: colorTexto,
                  fontSize: 28,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
