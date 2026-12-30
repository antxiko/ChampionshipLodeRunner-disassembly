# Secretos y fallos

Todo lo de esta página está leído en el listado, y lo que lleva el rótulo **Comprobado** está además ejecutado en nuestro emulador.

## El nivel 61

La ROM lleva 61 niveles, pero la partida acaba en el 60. El [61](LOS-NIVELES.html) lo juega solo el ordenador si no tocas nada en la portada durante unos cuatro segundos (`demostracion`, 0x40BB). Va a dos cuadros por movimiento, más deprisa de lo que se puede poner en el menú.

**Comprobado:** la demostración coge todo el oro, llega arriba con 6.500 puntos y vuelve a la portada.

## El final

![el final](../imagenes/final.gif)

*Con el nivel 60 dado por hecho en la memoria.*

Al pasar el 60 enseña una clave más, **TPOZ**. Después, CONGRATULATION, y te pide el nombre. Lo escribes, pulsas la barra y **ahí se acaba todo**: la instrucción siguiente es un salto a sí misma (`final_parado`, 0x42E1). El nombre no se guarda ni se usa, y para seguir hay que apagar o hacer RESET.

En esta versión **no hay código ni certificado** que calcular: lo que queda es la pantalla con tu nombre. Que sirviera para hacerle una foto es una suposición nuestra.

**Comprobado**, con el nombre escrito con las teclas.

## TPOZ no abre nada

Hay sesenta claves en la lista, pero el juego solo busca en las 59 primeras (`busca_clave`, 0x591E). La última, TPOZ, sería la del nivel 61. Si la escribes, empiezas en el nivel 1.

**Comprobado:** las 59 primeras, escritas una a una con las teclas, abren cada una su nivel. No hemos encontrado ninguna clave escondida fuera de esa lista.

## El código de otro juego

Entre los dibujos y el nivel 1 hay **233 bytes que no usa nadie** (0x8217). Casi todos son instrucciones, pero **de otro programa**: mueven objetos y llaman a rutinas que en este cartucho no existen. Se cortan a media instrucción justo donde empieza el nivel 1.

Es **el motor de [Zanac](https://antxiko.github.io/Zanac-disassembly/es/)**, el juego de naves de Compile que salió un año después. Lo hemos confirmado con nuestros propios listados de ese juego:

- La cuarta rutina hace lo mismo y en el mismo orden que uno de los enemigos de [la segunda versión de Zanac](https://antxiko.github.io/Zanac2-disassembly/es/), el número 2C: sale por arriba, elige una velocidad, apunta, se pone blanco y empieza a parpadear. Hasta el número con el que parpadea es el mismo.
- Hemos buscado tres de sus costumbres en casi 8.000 imágenes de cartuchos y discos. Aparte de este cartucho y de los recopilatorios, **solo los dos Zanac del primer MSX tienen las tres**.

Pero **no es ningún Zanac de los que salieron**: sus dibujos y sus velocidades no casan con ningún enemigo de esos dos, ni del de MSX2, ni del volcado que se conoce como «Beta». Lo más probable es que sea un trozo de **Zanac a medio hacer**, que quedó en la memoria al montar esta ROM. Si ya se llamaba así, no se puede saber.

## Restos de Lode Runner II

![NISHIMOTO](../imagenes/nishimoto.png)

En 0x7128 hay un marcador de récords que no se ve nunca: LODE RUNNER, HI-SCORE y **NISHIMOTO**. Está también en *Lode Runner II*. Quién era Nishimoto no lo dice.

De ese juego, que llevaba un editor de niveles, quedan aquí además unas **cuarenta rutinas que nadie llama**, muchas de dos instrucciones: leer las teclas del editor, escribir donde está el cursor, pasar de nivel... Y una comprobación a la que le han quitado el contenido: `siempre_42` (0x6FFA) contesta 42 y quien la llama pregunta si ha dicho 42.

## Fallos

### El mando de juego no vale para la clave

`lee_mandos_clave` (0x5CD4) lee la palanca y los botones, y en la instrucción siguiente **los borra**: les hace un OR con 255. Así que la clave, la espera al acabar cada nivel y el nombre del final solo van con el teclado.

**Comprobado:** con los dos botones apretados sigue esperando; con la barra, sale.

### Un lingote que borra una cuerda

Un guardia atrapado deja su lingote en la casilla de encima **sin mirar qué hay** (`guardia_deja_lingote`, 0x6101). Si había una cuerda o una escalera, desaparece, y al coger el oro queda aire. En un nivel donde esa cuerda haga falta, te puedes quedar encerrado.

**Comprobado**, colocando en la memoria al guardia, el agujero y la cuerda.

### Cavar en la última fila

Para cavar, el juego mira la casilla de debajo sin comprobar si estás ya en la última. En ese caso lee **la lista de agujeros abiertos** como si fuera el mapa. Si justo ahí hay un 2, la da por ladrillo y la estropea: ese otro agujero **no se cierra nunca**.

**Comprobado**, poniendo el agujero en la memoria; en una partida hace falta mucha casualidad.

### Un lingote en el aire no se coge entrando de lado

En el nivel 1 hay dos lingotes sin suelo debajo. Si llegas andando desde la escalera de al lado, **te caes antes de cogerlos**: primero se mira si caes y después si hay oro. Hay que pasar por ellos cayendo desde arriba.

**Comprobado** con uno de los dos.

### Cambiar de color gasta memoria

Cada vez que pulsas C en el menú se pierden **dos bytes de pila**, porque el juego vuelve a empezar el menú en lugar de regresar.

**Comprobado:** veinte cambios, cuarenta bytes. Hay sitio para cientos, así que jugando no se nota.

### De 97 vidas a 99

Al ganar una vida teniendo 97 pasas a 99, no a 98. **Comprobado.**

## Los volcados que circulan

El de esta web está marcado como bueno en las colecciones (sha1 `650381b9...`). Comparado con los otros que hemos visto:

- **Dos disquetes** llevan el mismo programa, byte a byte, con un cargador de 1990. En uno faltan las dos letras con las que el MSX reconoce un cartucho, que ahí no hacen falta.
- **Uno con los botones del mando cambiados**: cava al revés. Son dos bytes.
- **Uno que borra a Doug Smith** de la portada y pone PROSOFT y unas iniciales.
- **Dos de Prosoft estropeados**: les sobra un byte en 0x8000 y desde ahí todo va corrido, niveles incluidos. Tampoco ponen a la vista la segunda mitad del cartucho, lo que solo sirve si ya está copiada en memoria.
- **Una traducción al español**: solo cambia los textos.
- **Cuatro de 48 KB que son otro juego.** Se llaman igual, pero dentro pone REPROGRAMMED GAME @SEGA 1985, los niveles tienen nombre (NEW YORK CITY, TAKOYAKI, COMPILE...) y hay un editor.
