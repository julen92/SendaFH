## SendaFH 0.7.1 beta · Profesiones, mazmorras y tarjetas de objetivos

WoW Forever 1.60.1 · 1 de diciembre de 2026

### Guías de profesiones

- Acampada y cinco rutas combinadas suman 1.239 pasos para Alianza y Horda. Encontraréis las seis en Guías → Profesiones, tanto en esES como en esMX.
- Herboristería + Alquimia, Minería + Herrería, Minería + Ingeniería, Desuello + Peletería y Sastrería + Encantamiento os acompañan hasta 300. La guía señala los instructores, las zonas de recolección y las recetas de cada tramo. En los pasos con alternativas podéis elegir entre reunir los materiales o comprarlos en subasta.
- Acampada os guía para encender la hoguera, colocar un objeto de vuestra profesión y recibir su beneficio. Se añaden también Ganzúas, Herboristería + Minería y Pesca + Cocina.

### Tarjetas de objetivos

- Con la interfaz bloqueada, moved las tarjetas de enemigos y PNJ con Mayús + arrastrar. Si la desbloqueáis, basta con arrastrar. Un clic sigue seleccionando el objetivo.
- La posición se guarda por personaje y se recupera tras /reload. Si entráis en combate durante el arrastre, Senda espera a que termine el combate para guardar la posición. Gracias a Crispross por el reporte.

### Diario, mazmorras y navegación

- /senda libre crea un recorrido para las misiones de vuestro diario con destino conocido. /senda entregas reúne las que ya podéis entregar.
- Las nueve clases cuentan con una guía para su segundo conjunto de mazmorra. Dentro de la instancia podéis seguir los jefes derrotados, los objetivos del diario y el botín de misión pendiente.
- Revisadas 46 ubicaciones en 19 rutas y 14 entregas de grupo. La flecha tiene en cuenta la velocidad de montura, los portales de los Cielonatos de la Alianza y los teletransportes de Azshara.
- Ajustados los avisos de objetivos en el chat de grupo y la selección y marcado de raros. En Poblado Peloescarcha se corrige el objetivo de misión que aparecía dos veces.

### Progreso y actualización

- Las pruebas de migración comprueban las marcas manuales, los pasos omitidos y los objetivos fijados, incluidas las entregas de grupo que han cambiado de condición.
- Cerrad WoW por completo antes de actualizar y conservad vuestra carpeta WTF.

## SendaFH 0.7.0 · Beta local

• Los magos y paladines pueden elegir entre misiones y AoE. La elección se confirma en la guía y en el chat. Hasta aprender Ventisca (nivel 22 en esta ruta) o Consagración (nivel 20), se sigue el capítulo de misiones.
• Al pasar a los campamentos, la guía marca el lugar, el enemigo y el nivel objetivo. Al volver a misiones se recupera el capítulo que se estaba siguiendo si sigue abierto y pendiente.
• Las tarjetas muestran los enemigos y PNJ del paso activo, su retrato cuando el cliente dispone del modelo y el progreso del objetivo. En Dun Morogh se distinguen los lobos de la misión de otros con nombres parecidos.
• El configurador y Ajustes permiten elegir Senda Original, Polestar, Senda · Atlas, Pergamino y WoW Forever (Classic en Era). Senda Original sigue siendo el inicial. Si ya usabas otro aspecto, lo conservas hasta que elijas uno nuevo.
• Al completar un objetivo, SendaFH avisa en el chat de grupo. Cuando la misión queda lista para entregar, envía un único aviso. Puedes desactivarlo en Ajustes, Misiones, Grupo.
• El cambio de ruta conserva las pestañas de las guías, las marcas manuales y las misiones fijadas de cada personaje.

## SendaFH 0.6.6 · Beta preparada el 29 de noviembre de 2026

Flecha y rutas
• La flecha vuelve a calcular el camino si se pierde un temporizador. Un fallo en un tramo deja continuar las demás rutas pendientes.
• Monte Hyjal ofrece Fine Feathered Friend tras entregar Celastrus the Bitter. La flecha usa los tramos correspondientes al nuevo orden.

Misiones y profesiones
• En Shen’dralas, repara los pilones occidental y oriental con las piezas de Mordent y cuatro cristales por reparación. La guía reconoce cada objetivo en el diario.
• En Clarofluvial, Demar Brant ofrece Delivering Closure en 66,57 / 80,96. La guía, el Códice y la base de misiones apuntan al mismo personaje.
• Sastrería lleva los chalecos de tejido mágico hasta habilidad 200. A partir de ahí indica dónde aprender la cinta con Timothy Worthington (Alianza) o Daryl Stack (Horda). Se ajustaron las cantidades de tela e hilo.
• Los preparativos de mazmorra y las guías del Códice tienen en cuenta la clase, la facción y la misión anterior al ofrecer las variantes de los conjuntos de nivel 60.

Progreso
• Se conservan las decisiones marcadas en los pasos que cambian y en las dos ediciones de las rutas. Se verificaron las actualizaciones desde las revisiones 2 y 3.
• Pruebas locales con 25 partidas y comprobaciones específicas de navegación, mazmorras y guías. La beta está pendiente de validación dentro del juego.

# SendaFH 0.5.0-beta.1

First CurseForge publication of the Forever Hispano adaptation of Polestar.

- Includes the full Polestar v0.2.5-test.1 addon base and its 220 guides.
- Adds the Spanish guide catalogue and esES/esMX interface and name packs.
- Integrates the 122 esES improvements contributed to and merged into Polestar in PR #139.
- Includes the Hispano appearance, `/senda` commands and Forever Hispano support links.
- Updates version and website metadata for this distribution.
- Includes editable translation catalogues, guide sources and build tools under `SendaFH/Source/`.
- Keeps the eight addon directories at the ZIP root. Optional Windows migration scripts are kept in the separate source archive, outside the CurseForge installer.

## Validation

38 translation, name and complete-module loading checks passed; 42 Spanish text-layout checks passed. Both Spanish locales cover 1606/1606 interface strings with no format errors. All 220 guides load with no missing catalogue entries, and the navigation data integrity check passes. Full in-game route validation is still pending.

## Español

Primera publicación de SendaFH en CurseForge: adaptación de Polestar para Forever Hispano, con 220 guías, traducción, tema Hispano y las 122 mejoras de esES aportadas al proyecto original. Sigue siendo una beta; agradecemos los reportes de traducción y rutas.
