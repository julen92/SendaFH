# Contribuir a SendaFH

SendaFH adapta Polestar para Forever Hispano. Conservamos los créditos y las licencias originales;
los arreglos que también sirven para Polestar se proponen al proyecto original.

## Preparar el proyecto

Clona la rama `sendafh` y entra en el directorio `SendaFH`. Los 18 módulos de la beta y sus datos están en `addon/`. Para construirlos basta con Git y Python 3.10 o posterior. Para las pruebas instala Node.js 24 o posterior y Lua 5.1. En Windows, si el intérprete de Lua está fuera del `PATH`, asigna a la variable de entorno `LUA` la ruta a su ejecutable.

```sh
node --test tests/i18n.test.js tests/engine-l10n.test.js tests/names.test.js tests/sendafh-modules.test.js
node tools/senda-locale-audit.js
node tools/senda-guide-audit.js
node tools/sendafh.js nav check
python tools/package-senda.py
```

El ZIP queda en `dist/`. Para comparar dos compilaciones, indica un directorio de salida distinto en la segunda ejecución, por ejemplo `python tools/package-senda.py dist/comprobacion`. El empaquetador conserva los ZIP que ya existen.

Para comprobar las seis profesiones, ejecuta `node --test tests/upstream-044.test.js`. Para probar el texto español, ejecuta `node --test tests/text-fit.test.js` una vez con `SENDA_TEST_LOCALE=esES` y otra con `SENDA_TEST_LOCALE=esMX`. El flujo de GitHub Actions incluye los comandos completos de navegación y migración de progreso, con los datos de referencia y la versión de Lupa que utiliza. [Ver comprobaciones](.github/workflows/ci.yml)

## Traducir

- Interfaz: `addon/SendaFH/Locales/esES.lua` y `esMX.lua`.
- Los textos por guía están en `addon/SendaFH_Guides_esES/Texts.lua` y `addon/SendaFH_Guides_esMX/Texts.lua`. Los pasos y condiciones de las seis profesiones están en `addon/SendaFH_Guides/Professions044.lua`, y las dos rutas AoE están en `addon/SendaFH_Guides/AoE.lua`.
- Los nombres por identificador están en `addon/SendaFH_Names_esES/Names.lua` y `addon/SendaFH_Names_esMX/Names.lua`. Los catálogos históricos de `locales/` alimentan los diccionarios generales de `Core/`.
- Preferimos vocabulario de WoW: curar, mobs, leveo, XP, NPC y healer cuando encaje.
- Respeta los nombres del cliente y documenta los nombres exclusivos de Forever sin traducción confirmada.
- Mantén placeholders, IDs, condiciones, coordenadas y claves de protocolo.
- Revisa la diferencia generada y comprueba que no incorpora cambios ajenos al arreglo.

## Mantener nuevas versiones de Polestar

1. Anota tag y commit exactos de la nueva base. Conserva la beta actual para poder volver atrás.
2. Revisa el diff de upstream y sus notas antes de integrar cambios; no reemplaces la adaptación a ciegas.
3. Integra código y datos, manteniendo créditos, licencias y protocolos de packs externos.
4. Actualiza y revisa los catálogos; regenera lo necesario y pasa las comprobaciones.
5. Documenta los cambios reales y prepara una beta para el [plan de pruebas](docs/sendafh/PRUEBAS-BETA.md).
6. Propón por separado a Polestar los arreglos compartidos. Separa traducciones de marca y soporte propios.

Base de esta beta: Polestar `v0.2.5-test.1`, commit
`5445b96713ad1176da173721edd7aa927b29bf1a`.
Las 122 mejoras de esES del [PR #139](https://github.com/fitzforge/polestar/pull/139) ya están integradas.

## Corregir un bug

Abre o enlaza el Issue, reproduce el caso, cambia lo necesario y ejecuta las comprobaciones que
cubran el fallo. Añade una prueba cuando aporte cobertura útil. Documenta qué versión incorpora
el arreglo y pide al jugador que lo compruebe en el cliente real.
No marques una beta como estable sin revisar los criterios del plan de pruebas.
