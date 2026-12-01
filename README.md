<p align="center">
  <img src="docs/sendafh/portada.png" alt="SendaFH · Tu próxima misión, en español · Forever Hispano" width="100%">
</p>

<p align="center">
  <strong>SendaFH · Guías de leveo en español para World of Warcraft: Forever.</strong><br>
  Elige tu guía, sigue la flecha y retoma el mismo paso al volver a jugar.
</p>

<p align="center">
  <a href="https://discord.gg/qkW5Y8yzk6">Discord de Forever Hispano</a> ·
  <a href="https://github.com/julen92/SendaFH/issues/new/choose">Reportar un fallo</a> ·
  <a href="https://www.curseforge.com/wow/addons/sendafh">CurseForge</a> ·
  <a href="https://github.com/fitzforge/polestar">Polestar original</a>
</p>

## Descarga y versión

**SendaFH 0.7.1-r2 beta** está publicada para WoW Forever 1.60.1. Corrige el panel de guías y los nombres Silithus y Forjaalma, conservando el contenido y el progreso de la 0.7.1. [Descargar en CurseForge](https://www.curseforge.com/wow/addons/sendafh/files/9943388) · [Cambios de la beta](addon/SendaFH/CHANGELOG.txt) · [Verificación](docs/sendafh/0.7.1-r2/VERIFICACION.txt)

La descarga original de la 0.7.1 está archivada; utiliza esta revisión 2.

[![SendaFH 0.7.1 · Profesiones del 1 al 300 y modo libre](docs/sendafh/0.7.1/profesiones-modo-libre.webp)](https://www.curseforge.com/wow/addons/sendafh/files/9943388)

Anuncio de la comunidad · [Texto para Discord](docs/sendafh/0.7.1/changelog-discord.txt) · [Imagen en PNG](docs/sendafh/0.7.1/profesiones-modo-libre.png)

## Elige tu guía

- **Mago Escarcha, niveles 14–60.** Busca `AoE`, abre la guía de tu clase y sigue la flecha hasta el campamento. Cada tramo indica los enemigos y cómo agruparlos. Si personalizaste la antigua guía importada, Senda conserva tu copia.
- **Paladín Protección, niveles 20–60.** La ruta empieza al 20 con escudo y Consagración. Alianza y Horda tienen campamentos iniciales distintos y referencias para cada tramo.
- **Clarofluvial, Shen’dralas y Monte Hyjal.** Hay recorridos para ambas facciones, indicaciones para llegar a las cuevas y conexiones con los capítulos siguientes. Senda conserva la edición de la ruta que tu personaje ya había empezado.
- **Reputación y talentos.** En Desolace puedes escoger entre Gelkis y Magram. El asesor incluye 28 planes de talentos de Forever Hispano para nueve clases, con el reparto punto a punto hasta nivel 30 y enlaces a la guía de cada rama.
- **Profesiones.** En la categoría Profesiones puedes abrir Acampada y cinco recorridos de recolección y fabricación hasta 300. Las rutas combinan Herboristería y Alquimia, Minería y Herrería, Minería e Ingeniería, Desuello y Peletería, o Sastrería y Encantamiento. Al llegar a una especialización, marca tu elección en la guía.

![Selección de una guía AoE y consulta del campamento dentro de WoW](docs/sendafh/guias-0.6.4/senda-en-el-juego.gif)

[Ver los recorridos de Clarofluvial, Monte Hyjal, mago y paladín](docs/sendafh/guias-0.6.4/README.md)

## Flecha, misiones y progreso

La flecha combina rutas a pie, vuelos, barcos, portales y ascensores. En los edificios Cielonatos tiene en cuenta la planta del instructor. En Gnomeregan espera a que llegues a la puerta inferior. Al quedarte quieto reduce la frecuencia con la que consulta tu posición.

Los avisos de objetos indican qué misión necesita una pieza antes de borrarla y permiten recomprar una pila que acabas de vender. SendaFH avisa por el chat de grupo cuando completas un objetivo o una misión queda lista para entregar. Puedes desactivar los avisos en Ajustes, Misiones, Grupo. Usa `/senda grupo` para ver el paso compartido por un compañero y `/senda diario` para consultar el espacio del registro de misiones.

La 0.7.0 incorpora el configurador con Senda Original como aspecto inicial, las tarjetas de objetivos y la elección entre misiones y campamentos AoE para magos y paladines. El comando `/sendafh leveo` permite volver al capítulo de misiones que estabas siguiendo.

La beta 0.6.6 recupera las peticiones pendientes de la flecha, corrige el orden de Fine Feathered Friend en Hyjal, los dos pilones de Shen’dralas, el inicio de Delivering Closure y los instructores de Sastrería. Las guías de mazmorra comprueban la clase, la facción y los requisitos de los conjuntos de nivel 60.

**Configuración inicial.** Senda Original es el aspecto de una cuenta nueva. El asistente de siete pasos permite ajustar misiones, objetivos, grupos, el trazado en el mapa y la apariencia. Puedes volver a abrirlo con `/senda install`. Las cuentas existentes conservan su tema y su progreso. En Apariencia puedes previsualizar los cinco aspectos. Pergamino combina un fondo claro con letras oscuras.

Al restaurar copias de 25 personajes se conservaron 34 capítulos, 117 marcas manuales, cinco pasos omitidos y tres fijados. También se probaron las dos ediciones de las rutas y la actualización directa desde las revisiones 2 y 3. Estas pruebas se hicieron fuera del juego.

## Instalación y primeros pasos

1. Cierra WoW por completo. Descarga la revisión publicada desde CurseForge o prepara el ZIP de la beta desde esta rama.
2. Extrae las 18 carpetas del ZIP en `World of Warcraft/_forever_/Interface/AddOns/`. Conserva la carpeta `WTF`, que contiene el progreso de tus personajes.
3. Abre el juego. Usa `/senda` para mostrar la ventana, `/senda guias` para elegir una ruta y `/senda ajustes` para personalizarla.

## Desarrollo y procedencia

Para continuar el proyecto en otro PC, clona la rama de desarrollo y construye el ZIP desde la raíz con Python 3.10 o posterior.

```sh
git clone --branch sendafh https://github.com/julen92/SendaFH.git
cd SendaFH
python tools/package-senda.py
```

Los 18 módulos editables y sus datos están en `addon/`. El empaquetador escribe el ZIP y su huella SHA-256 en `dist/`. La suma del archivo publicado con el ID 9943388 es `3338c73b5a07f5ca1a73bb3200f4b20b3759d01dcbab3e4c7f471c18bc1c9074`. Las pruebas de guías, navegación, traducciones y progreso se pueden ejecutar fuera del juego. [Preparar el entorno y ejecutar las pruebas](CONTRIBUTING.md#preparar-el-proyecto)

Senda se basa en Polestar. Los capítulos 12–60, datos de misiones y parte de la navegación proceden de sus publicaciones. Forever Hispano mantiene los recorridos AoE, los planes de talentos, los textos españoles, los ajustes de navegación y las migraciones para las partidas de Senda. La 0.7.1 incorpora mejoras seleccionadas de Polestar 0.4.4 y 0.4.4.1. [Procedencia de los componentes](addon/SendaFH/THIRD_PARTY.md) · [Polestar](https://github.com/fitzforge/polestar)

## Ayúdanos a mejorarlo

| Has encontrado… | Dónde contarlo |
| --- | --- |
| Un error Lua o algo que no funciona | [Reportar un fallo](https://github.com/julen92/SendaFH/issues/new?template=bug-report.yml) |
| Un NPC mal situado, un objetivo que no cuenta o una ruta imposible | [Reportar un paso o una ruta](https://github.com/julen92/SendaFH/issues/new?template=wrong-step.yml) |
| Una frase en inglés, un nombre raro o una traducción que chirría | [Mejorar una traducción](https://github.com/julen92/SendaFH/issues/new?template=translation.yml) |
| Una idea para el addon | [Proponer una mejora](https://github.com/julen92/SendaFH/issues/new?template=feature-request.yml) |
| Una duda de instalación o de uso | [Discord de Forever Hispano](https://discord.gg/qkW5Y8yzk6) |

Incluye la versión de SendaFH, la guía y el paso, qué esperabas y qué ha ocurrido. Una captura y el informe del addon nos ayudan a encontrar el problema. Más detalles en [cómo reportar fallos](docs/sendafh/SOPORTE.md).

**Estos reportes son de SendaFH.** Si una mejora también sirve para Polestar, la proponemos al proyecto original. Polestar ya ha incorporado [122 mejoras de traducción en el PR #139](https://github.com/fitzforge/polestar/pull/139).

## Créditos y licencia

- **Polestar:** [Fitz / fitzforge y colaboradores](https://github.com/fitzforge/polestar), autores del proyecto original.
- **SendaFH:** adaptación, traducción y soporte de **Forever Hispano**.
- **Shortest Path Forever:** [Cillian Berragan / cjber](https://github.com/cjber/shortest-path-forever), cuyo motor de navegación integra Polestar.
- **Datos y nombres:** se conservan los créditos a Ding!, Yendi, pfQuest, Questie, QuestieDB, Carbonite y las demás fuentes utilizadas.

SendaFH es una adaptación de la comunidad; no es una versión oficial publicada por el equipo de Polestar. Conservamos las licencias y atribuciones originales, incluidas las específicas de datos, navegación y fuentes. Consulta [LICENSE](LICENSE), [LICENSE-EXCEPTION.md](LICENSE-EXCEPTION.md) y los [créditos ampliados](docs/sendafh/CREDITOS.md).

El [README original de Polestar](https://github.com/fitzforge/polestar/blob/1bf65e146007bddd9f2c63a66c29781a5e94b1bc/README.md) y su historial siguen disponibles como referencia.

---

<p align="center"><strong>Forever Hispano · Nos vemos en Azeroth.</strong></p>
