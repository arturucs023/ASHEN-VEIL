# ASHEN VEIL — GAME DESIGN DOCUMENT

**Versión:** 0.1
**Estado:** Borrador de preproducción aprobado
**Fecha:** 2026-12-13
**Género:** Action RPG 2D · Soulslike · Fantasía oscura
**Plataforma objetivo inicial:** PC (Windows), mando Xbox y teclado/ratón

---

## 1. Concepto

Una peregrinación vertical por un reino que está perdiendo sus nombres.

ASHEN VEIL es un Soulslike 2D side-scroller de exploración interconectada. El combate exige leer telegraphs, administrar resistencia y elegir cuándo atacar, bloquear, esquivar o ceder terreno. El mundo está conectado por atajos, campanas de descanso y rutas alternativas, y la narrativa se descubre mediante objetos, inscripciones, NPCs y el estado cambiante de las regiones.

La premisa central: **la ceniza no destruye las cosas, borra sus nombres**. Enemigos, jefes y NPCs son restos de un reino que ya no recuerda lo que fue.

## 2. Pilares de diseño

1. **El combate es una conversación.** Cada ataque tiene anticipación, compromiso y recuperación. Ganar significa entender, no repetir.
2. **El mundo recuerda.** La muerte deja una máscara, los atajos permanecen, los jefes caídos no vuelven y los NPCs cambian según el progreso.
3. **La ceniza revela nombres.** Progresión, narrativa y exploración comparten una misma metáfora: recuperar, gastar o borrar Nombres tiene consecuencias.
4. **Cada región tiene identidad.** Arquitectura, enemigos, paleta, sonido y reglas de navegación propias, unidas por una dirección artística coherente.

## 3. Bucle central

```text
Explorar → asumir riesgos → combatir → descansar → gastar Nombres
   ↑                                                ↓
   └──── nuevos atajos ← mejorar equipo/atributos ←──┘
```

Bucle de muerte:

```text
Morir → soltar Nombres en una Máscara de Ceniza → enemigos reaparecen
      → volver al lugar → recuperar o perder definitivamente
```

## 4. Protagonista: El Veedor

### 4.1 Identidad visual

- Figura alta y delgada, manto oscuro en capas y **velo largo y desgarrado** que oculta el rostro.
- Hombrera izquierda asimétrica con forma de **campana agrietada**.
- Antebrazo derecho envuelto en cadenas; pequeña campana rota en la cintura.
- Silueta legible: cabeza alargada con velo, hombro ancho a la izquierda, cintura estrecha, manto largo.
- Sin rostro visible: la expresividad llega por la postura, el velo, las manos y la respiración.

### 4.2 Rol narrativo

El Veedor pertenece a la orden que custodiaba la Campana Hueca y que participó en su ruptura. El jugador descubre progresivamente esa complicidad. La pregunta central no es “¿quién soy?”, sino “¿qué hice?”.

### 4.3 Animaciones requeridas

Idle, caminar, correr, saltar, caer, aterrizar, esquivar, rodar, ataque ligero, ataque pesado, ataques aéreos, bloqueo, parry, recibir daño, muerte e interacciones.

Cada animación debe mostrar **anticipación, impacto y recuperación**. El velo y el manto tienen movimiento secundario dibujado a mano.

## 5. Combate

### 5.1 Fundamentos

- Ataques ligeros y pesados con cadenas de combo limitadas.
- Esquiva con i-frames, esquiva direccional y rodada.
- Bloqueo con drenaje de resistencia; guard break al agotarla.
- Parry con ventana activa corta y contraataque/riposte.
- Ataques aéreos y ataques en salto.
- Poise, stagger, hitstop, knockback y estados de daño.

### 5.2 Resistencia

Se consume al atacar, esquivar, bloquear y usar habilidades. Se regenera tras un retardo que depende de la acción. El jugador debe administrar sus acciones; no hay regeneración gratuita durante el ataque enemigo.

### 5.3 Filosofía de combate

- **Legibilidad:** cada ataque enemigo tiene anticipación visual y sonora.
- **Compromiso:** atacar abre ventanas de vulnerabilidad.
- **Justicia:** las hitboxes coinciden con lo que se ve; no hay daño fuera de pantalla.
- **Peso:** hitstop, partículas, sonido y sacudida calibrados por tipo de arma y daño.
- **Maestría:** el jugador mejora aprendiendo patrones, no subiendo números.

### 5.4 Frame data

Cada ataque se define como un recurso de datos con:

- Startup, frames activos y recuperación.
- Ventanas de cancelación y encadenamiento.
- Hitboxes y hurtboxes por frame.
- Daño, poise, coste de resistencia, hitstop, knockback.
- SFX, VFX y escalado.

La animación es una representación del frame data; el resolver de combate es lógica determinista y testeable.

## 6. Armas y equipamiento

Categorías iniciales: espadas, mandobles, lanzas, hachas, dagas, armas pesadas y armas especiales.

Cada arma define:

- Daño, velocidad, alcance y consumo de resistencia.
- Moveset y animaciones propias.
- Ventanas de ataque.
- Escalado por atributo.
- Arte de arma (**Resonancia**) y coste.
- Mejoras y materiales.

Equipamiento: armas, armaduras, cascos, amuletos, anillos, consumibles y mejoras pasivas.

## 7. Progresión

### 7.1 Atributos

| Atributo | Efecto principal |
|---|---|
| Vitalidad | Vida máxima |
| Resistencia | Resistencia máxima y regeneración |
| Fuerza | Daño de armas pesadas, requisitos |
| Destreza | Daño de armas rápidas, velocidad de ataque |
| Fe | Cantos (magia) y curación |
| Arcano | Resonancias, estados y descubrimiento |

### 7.2 Nombres

Moneda de progresión y experiencia. Se obtienen al derrotar enemigos, encontrar secretos y cumplir objetivos. Se pierden al morir y quedan en una **Máscara de Ceniza**.

### 7.3 Campanas de Descanso

Puntos de control que permiten:

- Recuperar vida y recursos.
- Gestionar equipo e inventario.
- Subir de nivel.
- Reaparecer.
- Escuchar diálogos de NPCs.
- Activar atajos y cambios de mundo.

Descansar hace reaparecer a los enemigos normales. Los jefes derrotados permanecen derrotados.

## 8. Mundo y regiones

El mundo es interconectado, con un hub central (**El Campanario Roto**) y atajos que unen regiones.

| Región | Identidad | Enemigos | Jefe propuesto |
|---|---|---|---|
| Las Tierras Marchitas | Campos de ceniza, capillas en ruinas, viento | Peregrinos sin nombre, cuervos de ceniza | El Sepulturero de Nombres |
| La Catedral del Silencio | Gótico vertical, vitrales, campanas | Coro mudo, campaneros ciegos | La Abadesa del Velo |
| Las Catacumbas del Olvido | Hueso, musgo, oscuridad, faroles | Sepultureros, larvas de nombre | El Custodio de los Huesos |
| El Bosque de Cenizas | Árboles petrificados, hongos, niebla | Siervos de corteza, ciervos de ceniza | La Madre Hueca |
| La Fortaleza Desmoronada | Hierro, asedio, lluvia, estandartes | Caballeros caídos, ballesteros | El Último Alcaide |
| El Reino Sumergido | Palacio ahogado, verde azulado, oro | Nobles ahogados, sirenas de sal | La Reina sin Nombre |
| El Santuario Final | Campana Hueca, blanco ceniza, vacío | Ecos, Veedores antiguos | El Primer Veedor |

Cada región debe incluir: identidad visual, enemigos propios, ambientación sonora, secretos, atajos, objetos ocultos, NPCs, eventos y jefe o mini jefe.

## 9. Enemigos y jefes

### 9.1 Categorías

Básicos, rápidos, pesados, a distancia, defensivos, especiales y mini jefes.

Cada enemigo tiene: diseño visual, animaciones, IA, patrones, distancias de detección, estados, reacciones, daño y muerte.

### 9.2 Jefes

Cada jefe necesita personalidad, historia, silueta y arena propios. Debe tener:

- Fases y cambios de comportamiento.
- Pool de ataques con pesos y cooldowns.
- Ventanas de oportunidad claras.
- Música exclusiva.
- Recompensa especial.
- Dificultad justa: se aprende por observación, no por estadísticas infladas.

## 10. Narrativa y lore

Narrativa ambiental y fragmentada. El jugador descubre:

- Qué ocurrió con la Campana Hueca.
- Qué provocó el Velo de Ceniza.
- Quién es realmente el Veedor.
- Qué relación existe entre las regiones.
- Qué ocurrió con las civilizaciones anteriores.
- Qué representan los jefes.

Herramientas: NPCs misteriosos, diálogos, descripciones de objetos, inscripciones, eventos ambientales y narrativa indirecta. No se explica todo.

## 11. NPCs y misiones

NPCs con personalidad, estados, misiones y relaciones. Ejemplos:

- **La Monja sin Boca:** escucha confesiones que no puede repetir.
- **El Cartógrafo Ciego:** dibuja el mundo que ya no puede ver.
- **El Herrero de Nombres:** repara armas a cambio de recuerdos.

Las misiones se descubren por exploración y conversación. Sin marcadores genéricos ni listas de tareas.

## 12. Interfaz y experiencia de usuario

- Menú principal, HUD, inventario, equipo, atributos, mapa, diálogos, pausa, muerte y victoria.
- Estética medieval oscura en pixel art: hierro, pergamino, sellos de cera, tipografía bitmap.
- HUD minimalista: vida, resistencia, Resonancia, Nombres, arma y consumibles.
- Sin UI moderna genérica.

## 13. Sonido y música

- Música ambiental oscura, instrumentos acústicos, coros y percusión cinematográfica.
- Identidad sonora por región.
- Tema exclusivo por jefe.
- SFX de armaduras, impactos por material, ambientes y criaturas.
- Música adaptativa por capas (exploración, tensión, combate, fase de jefe).

## 14. Alcance y decisiones abiertas

- El alcance completo de siete regiones es un proyecto de varios años para un equipo pequeño. El plan prioriza un vertical slice antes de escalar.
- Cantidad final de jefes, armas y NPCs por definir.
- Sistema de carga de equipamiento: pendiente de validación en el vertical slice.
- Idiomas iniciales: español; localización posterior.
- Finales múltiples: pendiente de diseñar en detalle.

## 15. Referencias

Las referencias (Dark Souls, Blasphemous, Hollow Knight, Salt and Sanctuary, Ender Lilies) son orientativas para estudiar sensaciones y estructura de género. ASHEN VEIL no copia personajes, escenarios, enemigos, animaciones, música, interfaces ni otros elementos protegidos. Todo el contenido debe ser original.
