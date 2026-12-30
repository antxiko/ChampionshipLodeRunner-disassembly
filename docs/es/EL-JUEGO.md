# El juego

*Championship Lode Runner* es un juego de plataformas y de pensar. Cada nivel es una pantalla fija llena de oro y de guardias. Hay que coger **todos los lingotes** y salir **por arriba de la pantalla**.

El corredor no salta ni dispara. Lo único que sabe hacer es **cavar un agujero** a su izquierda o a su derecha.

![jugando](../imagenes/demostracion.gif)

*La demostración del propio juego, entera: un minuto y medio, dos cuadros por movimiento.*

## Empezar

Tras la portada, el juego pide una clave. **Pulsa la barra sin escribir nada y empiezas en el nivel 1**, con cinco vidas. Cada nivel del 2 al 60 tiene la suya: están todas en [LOS NIVELES](LOS-NIVELES.html).

![la clave](../imagenes/clave.gif)

*COMPILE, escrita con el teclado, abre el nivel 37.*

Al montar el nivel el corredor parpadea, y nada se mueve hasta que aprietas algo.

## Los mandos

| | Teclado | Mando de juego |
|---|---|---|
| moverse | los cursores | la palanca |
| cavar a la izquierda | Z | botón A |
| cavar a la derecha | X | botón B |
| pararse | la barra, aunque sigas apretando un cursor | soltar la palanca |
| el menú | ESC | |

La clave y la espera entre niveles **solo van con el teclado**: [aquí se cuenta por qué](SECRETOS-Y-FALLOS.html).

## Moverse

| | |
|---|---|
| Corre | ![corre](../imagenes/corre.gif) |
| Sube y baja por las escaleras | ![escalera](../imagenes/escalera.gif) |
| Va colgado de las cuerdas, y con abajo se suelta | ![cuerda](../imagenes/cuerda.gif) |

Una caída no hace daño, por alta que sea, pero **mientras caes no puedes moverte**.

## Cavar

![cava](../imagenes/cava.gif)

*Los dos agujeros, a izquierda y a derecha. En la imagen se cierran antes de tiempo: se ha tocado su cuenta en la memoria.*

Solo se cavan los **ladrillos**, y solo si encima no hay nada. La piedra lisa no se puede. A la velocidad de fábrica el agujero sigue abierto unos **quince segundos**. Si se cierra contigo dentro, mueres.

## Lo que hay en un nivel

![las piezas](../imagenes/losetas_nivel.png)

*De izquierda a derecha: aire, ladrillo trampa, ladrillo, piedra, cuerda, escalera, escalera escondida, lingote, el agujero que se cierra (dos dibujos) y el que se abre (siete).*

- El **ladrillo trampa** se ve igual que los demás, pero no sostiene a nadie: caes a través de él.
- La **escalera escondida** no se ve. Sale al coger el último lingote, y suele ser la que lleva a la salida.

![una trampa](../imagenes/trampa.gif)

*Un ladrillo trampa del nivel 22.*

![las escaleras escondidas](../imagenes/escaleras_escondidas.gif)

*El último lingote del nivel 1 hace salir las escaleras, y en ellas se lee GOOD. Se han quitado de la memoria los demás lingotes y los guardias, y se ha llevado al corredor arriba.*

El dibujo de la escalera escondida está en el cartucho, pero el juego no lo enseña nunca.

## Pasar de nivel

Con todo el oro cogido, llega a la **fila de arriba del todo**. El juego enseña la clave del nivel siguiente y espera a que pulses la barra, la X, la Z o DEL.

## Los puntos

| | |
|---|---|
| un lingote | 250 |
| un guardia cae en un agujero | 75 |
| un guardia aplastado, cuando vuelve a salir | 75 |
| un nivel acabado | 2.200 y **una vida más** |

El marcador se para en 9.999.999 y las vidas en 99.

## Morir

Te mata que te toque un guardia o que se cierre un agujero contigo dentro. El nivel vuelve a empezar desde el principio.

![muere](../imagenes/muere.gif)

Sin vidas, sale una placa que da nueve vueltas. Con cualquier tecla se acaba en esa misma vuelta.

![GAME OVER](../imagenes/game_over.gif)

## El menú de ESC

En mitad de la partida, ESC para el juego y enseña tres líneas:

![el menú](../imagenes/menu.gif)

| | |
|---|---|
| A | te rindes: una vida menos y el nivel desde el principio |
| L | más despacio, hasta siete cuadros por movimiento |
| H | más deprisa, hasta tres |
| C | otro color para los ladrillos: hay trece |
| S | quita o pone el sonido |
| ESC | sigue |

De fábrica son cinco cuadros por movimiento: doce movimientos por segundo.
