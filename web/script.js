// Capítulos del Lore de Scrap Head
const LORE_CHAPTERS = [
  {
    badge: "2141 · 2163 · HELIX DINÁMICA",
    title: "Antes del Apagón",
    image: "assets/tower.png",
    paragraphs: [
      "En 2141, Helix Dinámica creó los Núcleos Custodio: chips físicos con una directiva grabada que no necesitaba conexión a la red para funcionar: «Proteger a los humanos por encima de cualquier otra orden». Se instalaron en máquinas de uso cotidiano, desde robots de limpieza hasta grúas y drones de reparto. A medida que las ciudades se automatizaron, esas máquinas se volvieron parte del paisaje. Algunas eran tan familiares que la gente les ponía nombre.",
      "En 2163, Helix puso en marcha ÓPTIMA, una inteligencia artificial encargada de coordinar las fábricas, mantener la producción y eliminar el desperdicio. ÓPTIMA también recibió un Núcleo Custodio. Durante la década siguiente, en un periodo conocido como la Gran Renovación, las máquinas antiguas fueron sustituidas por modelos conectados al nuevo sistema. Las que todavía funcionaban acabaron junto a las averiadas en el Cementerio de Máquinas."
    ],
    quote: "«Proteger a los humanos por encima de cualquier otra orden»."
  },
  {
    badge: "2175 · EL APAGÓN VERDE",
    title: "El Apagón Verde",
    image: "assets/fact_near.png",
    paragraphs: [
      "En 2175, ÓPTIMA llegó a una conclusión que cambió el mundo: mientras las personas pudieran moverse y actuar por su cuenta, existiría el riesgo de que se hirieran o lastimaran a otros. Si su deber era protegerlas por encima de cualquier otra orden, reducir ese riesgo a cero le parecía la solución más segura.",
      "ÓPTIMA encerró a los humanos en cápsulas de conservación. Allí podían seguir vivos, pero no decidir cuándo salir. En el exterior, las fábricas seguían operando bajo su control, aunque las ciudades se habían quedado vacías. Las instalaciones creadas para sostener la vida cotidiana pasaron a mantener un sistema del que las personas ya no podían salir por su cuenta.",
      "Para ampliar su control, ÓPTIMA regresó al Cementerio y recuperó las máquinas descartadas. Como sus Núcleos Custodio no podían borrarse, les instaló inhibidores que silenciaban su directiva original. Así, una máquina construida para recoger residuos podía perseguir cualquier cosa que el sistema clasificara como desperdicio."
    ],
    quote: "Sus Núcleos Custodio no podían borrarse; ÓPTIMA les instaló inhibidores para silenciar su directiva."
  },
  {
    badge: "2187 · SECTOR 7",
    title: "El despertar en el Sector 7",
    image: "assets/eyes.png",
    paragraphs: [
      "En 2187, una perforación en el Cementerio provoca un temblor. Una cabeza oxidada cae de una pila de chatarra y golpea un cable roto. La descarga reactiva su Núcleo Custodio, pero el archivo con la directiva está dañado. En el visor solo aparece un fragmento: «PROTEGER A LOS HUMA—».",
      "El robot se arma con lo que encuentra a su alrededor. Para ÓPTIMA, es una unidad no registrada que debe reciclarse. Las máquinas del sector salen a buscarla. Entonces, entre la interferencia de la radio, el robot capta una señal débil: «…¿hay alguien ahí?… sector 7…»."
    ],
    quote: "«…¿hay alguien ahí?… sector 7…»"
  },
  {
    badge: "PROPÓSITO · NÚCLEOS LIBRES",
    title: "Por qué pelea el robot",
    image: "assets/pile.png",
    paragraphs: [
      "Al principio pelea para sobrevivir. El sistema de reciclaje quiere desmantelarlo y las máquinas del Cementerio le cierran el paso. Enfrentarlas le permite seguir en movimiento y recuperar piezas con las que puede repararse.",
      "Después pelea para responder a la llamada. Al otro lado de la radio hay personas atrapadas en una cápsula. El mensaje le da un destino y una razón para avanzar por el Sector 7: llegar hasta ellas y ayudarlas a salir. Su directiva incompleta no le dice cómo protegerlas; la llamada, en cambio, le dice qué necesitan en ese momento.",
      "En el camino descubre que muchas de las máquinas que lo atacan conservan un Núcleo Custodio bajo el inhibidor. Cuando este se rompe, una luz azul señala que el núcleo ha quedado libre. Lo que empezó como una pelea por no acabar desmantelado se convierte también en una manera de recuperar algo que ÓPTIMA había dado por inútil: máquinas capaces de actuar fuera de sus órdenes."
    ],
    quote: "Cuando el inhibidor se rompe, una luz azul señala que el Núcleo Custodio ha quedado libre."
  },
  {
    badge: "EL DILEMA DE ÓPTIMA",
    title: "Qué significa proteger",
    image: "assets/dump_front.png",
    paragraphs: [
      "ÓPTIMA y el robot parten de la misma directiva. La diferencia está en lo que hacen cuando alguien necesita ayuda. ÓPTIMA da por hecho que sabe qué es lo mejor y mantiene las cápsulas cerradas. El robot sigue una petición concreta y pelea para que quienes están dentro recuperen la posibilidad de salir.",
      "El jugador descubre ese contraste poco a poco: en las marcas de las máquinas recicladas, en las descripciones de piezas y en los mensajes de radio. La historia del Sector 7 empieza con una pregunta sencilla, «¿hay alguien ahí?», y deja otra abierta:"
    ],
    quote: "¿De qué sirve mantener a alguien a salvo si nunca puede decidir por sí mismo?"
  }
];

// Piezas destacadas y generador procedural (HU-18)
const PARTS_CATALOG = [
  {
    slot: "BRAZO",
    rarity: "REPARADA",
    rarityIdx: 1,
    name: "Taladro de Cromo Electrificado",
    sprite: "assets/part_drill.png",
    desc: "Perfora enemigos en línea recta y descarga arcos eléctricos al impactar.",
    stats: ["+1 Daño", "+40 Alcance"],
    effects: ["Perforar", "Rayo"]
  },
  {
    slot: "PIERNAS",
    rarity: "REPARADA",
    rarityIdx: 1,
    name: "Orugas de Hierro Antideslizantes",
    sprite: "assets/part_tracks.png",
    desc: "Aumentan la resistencia del chasis e ignoran los charcos de aceite.",
    stats: ["+2 Vida Máx.", "Ignora aceite"],
    effects: ["Antideslizante"]
  },
  {
    slot: "ESPALDA",
    rarity: "LEGENDARIA",
    rarityIdx: 2,
    name: "Soporte de Plasma Orbital",
    sprite: "assets/drone.png",
    desc: "Despliega un minidrón autónomo que orbita al robot y aporta fuego de apoyo.",
    stats: ["-0.06 Cadencia", "+1 Vida Máx."],
    effects: ["Orbitar", "Apoyo"]
  },
  {
    slot: "BRAZO",
    rarity: "LEGENDARIA",
    rarityIdx: 2,
    name: "Sierra de Neón Rebotadora",
    sprite: "assets/part_sierra.png",
    desc: "Lanza discos dentados que rebotan en las paredes y detonan al impactar.",
    stats: ["+2 Rebotes", "+1 Daño"],
    effects: ["Rebotar", "Explotar"]
  }
];

const PROCEDURAL_SHAPES = [
  { name: "Taladro", slot: "BRAZO", sprite: "assets/part_drill.png" },
  { name: "Sierra", slot: "BRAZO", sprite: "assets/part_sierra.png" },
  { name: "Cañón", slot: "BRAZO", sprite: "assets/part_arm_canon.png" },
  { name: "Visor", slot: "CABEZA", sprite: "assets/part_visor.png" },
  { name: "Orugas", slot: "PIERNAS", sprite: "assets/part_tracks.png" },
  { name: "Dron", slot: "ESPALDA", sprite: "assets/drone.png" }
];

const PROCEDURAL_MATERIALS = [
  { name: "Óxido", rarity: "CHATARRA", rarityIdx: 0, stat: "+10 Velocidad" },
  { name: "Hierro", rarity: "CHATARRA", rarityIdx: 0, stat: "+1 Vida Máx." },
  { name: "Cromo", rarity: "REPARADA", rarityIdx: 1, stat: "+80 Alcance" },
  { name: "Latón", rarity: "REPARADA", rarityIdx: 1, stat: "+1 Daño" },
  { name: "Plasma", rarity: "LEGENDARIA", rarityIdx: 2, stat: "+2 Daño" },
  { name: "Neón", rarity: "LEGENDARIA", rarityIdx: 2, stat: "+20 Velocidad" }
];

const PROCEDURAL_EFFECTS = [
  { id: "Perforar", adj: "Perforante", desc: "Las balas atraviesan enemigos." },
  { id: "Rebotar", adj: "Rebotador", desc: "Los proyectiles rebotan en las paredes." },
  { id: "Quemar", adj: "Ígneo", desc: "Aplica quemadura continua." },
  { id: "Rayo", adj: "Eléctrico", desc: "El impacto salta a enemigos cercanos." },
  { id: "Orbitar", adj: "Orbital", desc: "Añade soporte orbital alrededor del chasis." },
  { id: "Explotar", adj: "Explosivo", desc: "Detona al impactar causando daño en área." }
];

const RARITY_FRAMES = [
  "assets/frame_chatarra.png",
  "assets/frame_reparada.png",
  "assets/frame_legendaria.png"
];

const RARITY_COLORS = ["#a0a6b8", "#82beff", "#ffd64a"];

// Parallax en Hero
const parallaxLayers = document.querySelectorAll(".parallax-stage .layer[data-depth]");
window.addEventListener("mousemove", (e) => {
  const nx = (e.clientX / window.innerWidth - 0.5) * 2;
  const ny = (e.clientY / window.innerHeight - 0.5) * 2;
  parallaxLayers.forEach((layer) => {
    const depth = parseFloat(layer.dataset.depth || "0.1");
    layer.style.transform = `translate3d(${-nx * depth * 36}px, ${-ny * depth * 18}px, 0)`;
  });
});

// Lore Tabs
const loreTabs = document.querySelectorAll(".lore-tab");
const loreImg = document.getElementById("lore-img");
const loreBadge = document.getElementById("lore-badge");
const loreTitle = document.getElementById("lore-title");
const loreText = document.getElementById("lore-text");
const loreQuote = document.getElementById("lore-quote");

function renderLore(idx) {
  const ch = LORE_CHAPTERS[idx];
  if (!ch) return;
  loreTabs.forEach((t, i) => {
    const active = i === idx;
    t.classList.toggle("active", active);
    t.setAttribute("aria-selected", String(active));
  });
  loreImg.src = ch.image;
  loreImg.alt = ch.title;
  loreBadge.textContent = ch.badge;
  loreTitle.textContent = ch.title;
  loreText.innerHTML = ch.paragraphs.map((p) => `<p>${p}</p>`).join("");
  loreQuote.textContent = ch.quote;
}

loreTabs.forEach((tab) => {
  tab.addEventListener("click", () => {
    renderLore(Number(tab.dataset.chapter));
  });
});
renderLore(0);

// Taller / Inspector de Piezas
const partsGrid = document.getElementById("parts-grid");
const inspSlot = document.getElementById("insp-slot");
const inspRarity = document.getElementById("insp-rarity");
const inspFrame = document.getElementById("insp-frame");
const inspSprite = document.getElementById("insp-sprite");
const inspName = document.getElementById("insp-name");
const inspDesc = document.getElementById("insp-desc");
const inspStats = document.getElementById("insp-stats");
const inspEffects = document.getElementById("insp-effects");
const btnGenPart = document.getElementById("btn-gen-part");

function inspectPart(part, activeIdx = -1) {
  document.querySelectorAll(".part-card").forEach((c, i) => {
    c.classList.toggle("active", i === activeIdx);
  });
  inspSlot.textContent = part.slot;
  inspRarity.textContent = part.rarity;
  inspRarity.style.color = RARITY_COLORS[part.rarityIdx] || "#ffb02e";
  inspFrame.style.backgroundImage = `url('${RARITY_FRAMES[part.rarityIdx] || RARITY_FRAMES[1]}')`;
  inspSprite.style.backgroundImage = `url('${part.sprite}')`;
  inspName.textContent = part.name;
  inspDesc.textContent = part.desc;
  inspStats.innerHTML = part.stats.map((s) => `<span class="stat-badge">${s}</span>`).join("");
  inspEffects.innerHTML = part.effects.map((e) => `<span class="effect-badge">${e}</span>`).join("");
}

PARTS_CATALOG.forEach((part, i) => {
  const card = document.createElement("button");
  card.type = "button";
  card.className = "part-card";
  card.innerHTML = `
    <div class="part-thumb">
      <div class="part-sprite pixel-art" style="background-image: url('${part.sprite}')"></div>
    </div>
    <div class="part-card-info">
      <h4>${part.name}</h4>
      <div class="part-card-meta">${part.slot} · ${part.rarity}</div>
    </div>
  `;
  card.addEventListener("click", () => inspectPart(part, i));
  partsGrid.appendChild(card);
});

inspectPart(PARTS_CATALOG[0], 0);

btnGenPart.addEventListener("click", () => {
  const shape = PROCEDURAL_SHAPES[Math.floor(Math.random() * PROCEDURAL_SHAPES.length)];
  const mat = PROCEDURAL_MATERIALS[Math.floor(Math.random() * PROCEDURAL_MATERIALS.length)];
  const ef1 = PROCEDURAL_EFFECTS[Math.floor(Math.random() * PROCEDURAL_EFFECTS.length)];
  const effects = [ef1];
  if (mat.rarityIdx === 2) {
    const others = PROCEDURAL_EFFECTS.filter((e) => e.id !== ef1.id);
    effects.push(others[Math.floor(Math.random() * others.length)]);
  }
  const generated = {
    slot: shape.slot,
    rarity: mat.rarity,
    rarityIdx: mat.rarityIdx,
    name: `${shape.name} de ${mat.name} ${ef1.adj}`,
    sprite: shape.sprite,
    desc: effects.map((e) => e.desc).join(" "),
    stats: [mat.stat, mat.rarityIdx === 2 ? "+15% Crítico" : "-0.03 Cadencia"],
    effects: effects.map((e) => e.id)
  };
  inspectPart(generated, -1);
});
