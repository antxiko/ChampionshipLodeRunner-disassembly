# Los guardias

Hay entre uno y cinco por nivel. Van **a la mitad de velocidad que tú**: en un movimiento se mueven los tres primeros y en el siguiente los otros dos.

## Cómo deciden

No van en línea recta hacia ti. Cada vez que un guardia llega al centro de una casilla hace esto (`elige_orden`, 0x652D):

1. **¿Estamos en la misma fila y puedo llegar andando?** Entonces va hacia ti.
2. Si no, mira toda la parte de su fila a la que llega sin caerse. En cada escalera, y en cada sitio por donde se puede bajar, calcula **a qué fila acabaría**.
3. Le pone nota a cada opción y se queda con la más baja (`nota`, 0x6691):

| Dónde acabaría | Nota |
|---|---|
| en tu misma fila | las columnas que lo separan de ti |
| por encima de ti | 100 y las filas de diferencia |
| por debajo de ti | 200 y las filas de diferencia |

Por eso un guardia **prefiere quedar por encima de ti** antes que por debajo, aunque tenga que alejarse para conseguirlo. Y por eso se le puede llevar a donde uno quiera.

Las trampas no los engañan: al calcular el camino, un ladrillo trampa cuenta como aire.

## El oro

Un guardia que pasa por el centro de un lingote se lo queda, pero **no siempre**: 96 veces de cada 128, según un número al azar. Y al cambiar de dirección lo suelta 110 veces de cada 128, si está en una casilla vacía con algo debajo.

No hay nada que delate al que lo lleva: el dibujo es el mismo.

## En un agujero

![un guardia atrapado](../imagenes/guardia_atrapado.gif)

*El guardia cae, deja el lingote encima, se le puede pasar por la cabeza y luego sale. El lingote se lo hemos dado nosotros en la memoria.*

Pasa casi seis segundos dentro. Al final se agita, y sale por arriba. Si llevaba oro, lo deja en la casilla de encima; si ahí ya había un lingote, el suyo se pierde y cuenta como cogido.

Si el agujero se cierra antes, lo aplasta y vuelve a aparecer arriba, en una columna al azar de la primera fila con sitio:

![un guardia aplastado](../imagenes/guardia_aplastado.gif)

*El agujero se cierra pronto porque se ha tocado su cuenta en la memoria.*

**Si llevaba un lingote, el lingote desaparece y cuenta como cogido.** Aplastar a un guardia cargado ahorra ir a por ese oro.

## Entre ellos

No se atraviesan. Antes de moverse cada uno mira si hay otro en esa dirección, y si lo hay se espera. En una escalera, el que baja y se encuentra a otro da media vuelta.

Mientras un guardia está apareciendo no mata ni estorba.
