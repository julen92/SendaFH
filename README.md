<p align="center">
  <img src="docs/sendafh/portada.png" alt="SendaFH · Tu próxima misión, en español · Forever Hispano" width="100%">
</p>

<p align="center">
  <strong>Guías de leveo para World of Warcraft: Forever, adaptadas para Forever Hispano.</strong><br>
  Misiones, rutas y objetivos en español, dentro del juego.
</p>

<p align="center">
  <a href="https://discord.gg/qkW5Y8yzk6">Discord de Forever Hispano</a> ·
  <a href="https://github.com/julen92/SendaFH/issues/new/choose">Reportar un fallo</a> ·
  <a href="https://www.curseforge.com/wow/addons/sendafh">CurseForge</a> ·
  <a href="https://github.com/fitzforge/polestar">Polestar original</a>
</p>

## Clarofluvial, Monte Hyjal y grindeo AoE

Clarofluvial tiene una ruta para cada facción. Monte Hyjal reúne 160 pasos y continúa hacia Silithus. En la beta 0.6.4, busca **AoE** en `/senda guides` para empezar con **Mago Escarcha al 14** o **Paladín Protección al 20**. El 22 es el objetivo del primer campamento de paladín.

![Las cuatro guías de SendaFH](docs/sendafh/guias-0.6.4/guias-de-senda.gif)

[Ver las cinco demostraciones dentro del juego](docs/sendafh/guias-0.6.4/README.md) · [Descargas oficiales de SendaFH](https://www.curseforge.com/wow/addons/sendafh/files)

## Qué es SendaFH

**SendaFH es una adaptación de [Polestar](https://github.com/fitzforge/polestar), de Fitz y sus colaboradores**, mantenida por Forever Hispano. Partimos de su trabajo y añadimos nuestra traducción, estilo visual y soporte para la comunidad hispana.

La idea es que puedas centrarte en jugar: qué misión aceptar, qué mobs necesitas, dónde entregar y cómo llegar al siguiente objetivo.

| Durante el leveo | Lo que encontrarás |
| --- | --- |
| **Misiones paso a paso** | Objetivos y progreso en la ventana de la guía. |
| **220 guías en la beta preparada** | Leveo, clases, profesiones, monturas y más contenido de la base de Polestar. |
| **Flecha y rutas** | Caminos a pie y viajes con vuelos, barcos, zepelines, portales y piedra de hogar. |
| **Clases y mazmorras** | Cadenas de clase, avisos de grupo, misiones de mazmorra y requisitos de acceso. |
| **Equipo y progreso** | Consejos de equipo, planes de talentos disponibles y seguimiento de XP. |
| **Español y comunidad** | Interfaz esES y esMX, traducción de guías y nombres localizados cuando existen en los datos del juego. |

Las funciones de la base son trabajo de Polestar y de los proyectos que integra. Nuestra aportación se centra en la adaptación para Forever Hispano. Consulta los [créditos](docs/sendafh/CREDITOS.md).

## Estado y descarga

**Versión enviada a CurseForge: `0.5.0-beta.1`, basada en Polestar `v0.2.5-test.1`.**

La primera beta se ha enviado a CurseForge y figura como **Under Review** (comprobado el 16 de octubre de 2026). **Aún debe aprobarla su equipo de moderación**; mientras tanto, la ficha puede no estar visible para otros usuarios. Cuando la aprueben, estará en **[SendaFH en CurseForge](https://www.curseforge.com/wow/addons/sendafh)**. Al estar clasificada como beta, puede requerir activar el filtro de archivos beta o entrar desde el enlace directo.

El instalable incluye las ocho carpetas del addon y las fuentes editables, catálogos y herramientas en `SendaFH/Source/`. **Code → Download ZIP descarga esta rama de GitHub; no es el instalable de SendaFH.** Esta rama contiene las fuentes de los ocho módulos de la distribución, los catálogos editables, las herramientas de construcción y las pruebas. Las fuentes también acompañan al ZIP de CurseForge. Los módulos opcionales de otros idiomas y el grabador original no forman parte del instalable publicado.

Parte de la traducción está asistida por IA y necesita revisión jugando. Algunos nombres exclusivos de Forever pueden seguir en inglés. Las rutas también están en beta: si una flecha te manda por un sitio imposible, [repórtalo](https://github.com/julen92/SendaFH/issues/new?template=wrong-step.yml).

## Pruebas y desarrollo

- [Apúntate a la ronda de testers](https://discord.com/channels/1560465332907417712/1560697229977722990) o sigue los resultados en [GitHub #1](https://github.com/julen92/SendaFH/issues/1).
- [Plan de pruebas de la beta](docs/sendafh/PRUEBAS-BETA.md): rutas, checklist y criterios para preparar una Release.
- [Cómo contribuir y mantener las updates](CONTRIBUTING.md).
- [Guion para grabar la demo dentro del juego](docs/sendafh/GRABAR-DEMO.md).

Requisitos: Node.js 24+, Lua 5.1 y Python 3. Para reconstruir el ZIP instalable desde este repositorio:

```sh
python tools/sendafh-curseforge.py --output ../dist
```

Las fuentes del addon están en `addon/`; los catálogos de traducción en `locales/` y las guías editables en `guides/`. La compilación del ZIP usa los datos generados que ya acompañan a la versión. Regenerar datos originales de WoW requiere las entradas locales indicadas por las herramientas.

## Así se ve

<p align="center">
  <img src="docs/sendafh/guia.png" alt="Vista previa de la ventana de guía de SendaFH, con objetivos y progreso" width="760">
</p>

<p align="center">
  <img src="docs/sendafh/opciones.png" alt="Vista previa de las opciones de apariencia de SendaFH en español" width="760">
</p>

*Vistas previas generadas con la interfaz Lua de la beta y datos de ejemplo, fuera del juego. No son capturas de una sesión real.*

## Instalación de la beta

Cuando tengas el **ZIP instalable de SendaFH**:

1. **Cierra WoW por completo.**
2. Guarda una copia de tus carpetas anteriores fuera de `Interface/AddOns`.
3. Descomprime las ocho carpetas del paquete directamente en `Interface/AddOns`, sin una carpeta extra entre medias.
4. Conserva `WTF`: ahí están tus ajustes y el progreso guardado.
5. Abre el juego y revisa que los módulos de SendaFH estén activados en la lista de addons.

<details>
<summary>Las ocho carpetas que debe incluir el instalable</summary>

```text
Interface/AddOns/
├── SendaFH/
├── SendaFH_Guides/
├── SendaFH_ItemDB/
├── SendaFH_QuestDB/
├── SendaFH_Codex/
├── SendaFH_Nav/
├── SendaFH_Names_esES/
└── SendaFH_Names_esMX/
```

Se carga el paquete de nombres que corresponda al idioma de tu cliente.

</details>

**Si vienes de SendaFH 0.4.0:** sustituye las carpetas por las nuevas y conserva `WTF`; no necesitas repetir la migración. Un `/reload` no basta para cargar los módulos nuevos.

**Si vienes de Polestar:** consulta primero el [Discord](https://discord.gg/qkW5Y8yzk6) y las instrucciones del paquete. El ZIP de CurseForge no incluye los scripts opcionales de migración de Windows; pide ayuda para conservar tu progreso con el juego cerrado. Conserva una copia de seguridad y evita tener ambos addons activos a la vez.

## Primeros pasos

- Escribe **`/senda`** para mostrar la guía.
- Usa **`/senda guides`** para elegir otra guía y **`/senda options`** para abrir los ajustes.
- Si encuentras un problema, pulsa el botón de fallo de la guía o usa **`/senda report`** para copiar el informe.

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
