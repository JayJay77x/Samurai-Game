import * as THREE from 'three';

const TAU = Math.PI * 2;
const clamp = (value, min, max) => Math.max(min, Math.min(max, value));
const smoothstep = (edge0, edge1, x) => {
  const t = clamp((x - edge0) / (edge1 - edge0), 0, 1);
  return t * t * (3 - 2 * t);
};

function seededRandom(seed = 42) {
  let state = seed >>> 0;
  return () => {
    state += 0x6d2b79f5;
    let t = state;
    t = Math.imul(t ^ (t >>> 15), t | 1);
    t ^= t + Math.imul(t ^ (t >>> 7), t | 61);
    return ((t ^ (t >>> 14)) >>> 0) / 4294967296;
  };
}

function material(color, options = {}) {
  return new THREE.MeshStandardMaterial({
    color,
    roughness: 0.83,
    ...options,
  });
}

function addBox(parent, size, position, mat, options = {}) {
  const mesh = new THREE.Mesh(new THREE.BoxGeometry(...size), mat);
  mesh.position.set(...position);
  mesh.castShadow = options.castShadow ?? true;
  mesh.receiveShadow = options.receiveShadow ?? true;
  if (options.rotation) mesh.rotation.set(...options.rotation);
  parent.add(mesh);
  return mesh;
}

function addCylinder(parent, radii, height, position, mat, segments = 12, options = {}) {
  const mesh = new THREE.Mesh(
    new THREE.CylinderGeometry(radii[0], radii[1], height, segments),
    mat,
  );
  mesh.position.set(...position);
  mesh.castShadow = options.castShadow ?? true;
  mesh.receiveShadow = options.receiveShadow ?? true;
  if (options.rotation) mesh.rotation.set(...options.rotation);
  parent.add(mesh);
  return mesh;
}

function addSphere(parent, radius, position, mat, scale = [1, 1, 1], options = {}) {
  const mesh = new THREE.Mesh(new THREE.SphereGeometry(radius, 16, 12), mat);
  mesh.position.set(...position);
  mesh.scale.set(...scale);
  mesh.castShadow = options.castShadow ?? true;
  mesh.receiveShadow = options.receiveShadow ?? true;
  parent.add(mesh);
  return mesh;
}

function makeNoiseTexture(baseColor, seed, roughness = 0.08) {
  const random = seededRandom(seed);
  const canvas = document.createElement('canvas');
  canvas.width = 512;
  canvas.height = 512;
  const ctx = canvas.getContext('2d');
  ctx.fillStyle = baseColor;
  ctx.fillRect(0, 0, 512, 512);
  const image = ctx.getImageData(0, 0, 512, 512);
  for (let i = 0; i < image.data.length; i += 4) {
    const shift = (random() - 0.5) * roughness * 255;
    image.data[i] = clamp(image.data[i] + shift, 0, 255);
    image.data[i + 1] = clamp(image.data[i + 1] + shift, 0, 255);
    image.data[i + 2] = clamp(image.data[i + 2] + shift, 0, 255);
  }
  ctx.putImageData(image, 0, 0);
  for (let i = 0; i < 950; i += 1) {
    const alpha = random() * 0.1;
    ctx.fillStyle = random() > 0.5 ? `rgba(240,232,203,${alpha})` : `rgba(24,43,33,${alpha})`;
    const r = 0.3 + random() * 1.7;
    ctx.beginPath();
    ctx.arc(random() * 512, random() * 512, r, 0, TAU);
    ctx.fill();
  }
  const texture = new THREE.CanvasTexture(canvas);
  texture.colorSpace = THREE.SRGBColorSpace;
  texture.wrapS = THREE.RepeatWrapping;
  texture.wrapT = THREE.RepeatWrapping;
  texture.anisotropy = 8;
  return texture;
}

function terrainHeight(x, z) {
  const distance = Math.max(Math.abs(x), Math.abs(z));
  const rise = smoothstep(58, 158, distance) ** 1.65 * 23;
  const blend = smoothstep(34, 75, distance);
  const undulation = (
    Math.sin(x * 0.047 + z * 0.031) * 0.8
    + Math.cos(z * 0.071 - x * 0.026) * 0.62
    + Math.sin((x + z) * 0.105) * 0.23
  ) * blend;
  return rise + undulation;
}

function addTerrain(scene) {
  const size = 360;
  const geometry = new THREE.PlaneGeometry(size, size, 150, 150);
  geometry.rotateX(-Math.PI / 2);
  const positions = geometry.attributes.position;
  for (let i = 0; i < positions.count; i += 1) {
    const x = positions.getX(i);
    const z = positions.getZ(i);
    positions.setY(i, terrainHeight(x, z));
  }
  geometry.computeVertexNormals();
  const grass = makeNoiseTexture('#718465', 914, 0.095);
  grass.repeat.set(20, 20);
  const ground = new THREE.Mesh(
    geometry,
    material('#a0a989', { map: grass, roughness: 1, vertexColors: false }),
  );
  ground.receiveShadow = true;
  ground.position.y = -0.04;
  scene.add(ground);

  const clearingTexture = makeNoiseTexture('#70634c', 148, 0.16);
  clearingTexture.repeat.set(7, 6);
  const clearing = new THREE.Mesh(
    new THREE.CircleGeometry(1, 80),
    material('#9b8b6a', { map: clearingTexture, roughness: 1 }),
  );
  clearing.rotation.x = -Math.PI / 2;
  clearing.scale.set(23.5, 19.2, 1);
  clearing.position.set(0, 0.025, 0.6);
  clearing.receiveShadow = true;
  scene.add(clearing);
}

function addRibbonPath(scene, points, width, color = '#9b8a6a', opacity = 1) {
  const curve = new THREE.CatmullRomCurve3(
    points.map(([x, z]) => new THREE.Vector3(x, terrainHeight(x, z) + 0.07, z)),
    false,
    'centripetal',
  );
  const samples = Math.max(40, points.length * 24);
  const vertices = [];
  const indices = [];
  for (let i = 0; i <= samples; i += 1) {
    const t = i / samples;
    const point = curve.getPoint(t);
    const tangent = curve.getTangent(t).normalize();
    const perpendicular = new THREE.Vector3(-tangent.z, 0, tangent.x).normalize();
    const taper = Math.min(1, 0.54 + Math.min(t, 1 - t) * 6);
    const halfWidth = width * taper * 0.5;
    vertices.push(
      point.x + perpendicular.x * halfWidth, point.y, point.z + perpendicular.z * halfWidth,
      point.x - perpendicular.x * halfWidth, point.y, point.z - perpendicular.z * halfWidth,
    );
    if (i < samples) {
      const a = i * 2;
      indices.push(a, a + 1, a + 2, a + 1, a + 3, a + 2);
    }
  }
  const geometry = new THREE.BufferGeometry();
  geometry.setAttribute('position', new THREE.Float32BufferAttribute(vertices, 3));
  geometry.setIndex(indices);
  geometry.computeVertexNormals();
  const path = new THREE.Mesh(
    geometry,
    material(color, { roughness: 1, transparent: opacity < 1, opacity, side: THREE.DoubleSide }),
  );
  path.receiveShadow = true;
  scene.add(path);
  return path;
}

function addHouse(scene, config) {
  const {
    x, z, width, depth, wallHeight = 2.8, roofRise = 1.7,
    plaster = '#d2cbb5', timber = '#493a2d', roof = '#343b39',
    style = 'residence', porch = true,
  } = config;
  const group = new THREE.Group();
  group.position.set(x, terrainHeight(x, z), z);
  scene.add(group);

  const wood = material(timber, { roughness: 0.88 });
  const plasterMat = material(plaster, { roughness: 0.98 });
  const roofMat = material(roof, { roughness: 0.9 });
  const shadowWood = material('#302c26', { roughness: 0.92 });
  const floor = material('#62513c', { roughness: 1 });

  addBox(group, [width + 0.6, 0.46, depth + 0.6], [0, 0.23, 0], floor);
  addBox(group, [width, wallHeight, depth], [0, 0.46 + wallHeight / 2, 0], plasterMat);

  // Gable ends keep the roofline legible from the courtyard.
  const gablePositions = [];
  for (const side of [-1, 1]) {
    const zFace = side * (depth / 2 - 0.015);
    const vertices = new Float32Array([
      -width / 2, 0.46 + wallHeight, zFace,
      width / 2, 0.46 + wallHeight, zFace,
      0, 0.46 + wallHeight + roofRise, zFace,
    ]);
    const geometry = new THREE.BufferGeometry();
    geometry.setAttribute('position', new THREE.BufferAttribute(vertices, 3));
    geometry.setIndex([0, 1, 2]);
    geometry.computeVertexNormals();
    const gable = new THREE.Mesh(geometry, plasterMat);
    gable.material = plasterMat.clone();
    gable.material.side = THREE.DoubleSide;
    gable.castShadow = true;
    group.add(gable);
  }

  const slope = Math.atan2(roofRise, depth / 2);
  const slopeLength = Math.hypot(depth / 2 + 0.46, roofRise) + 0.05;
  for (const sign of [-1, 1]) {
    const panel = addBox(
      group,
      [width + 1.2, 0.38, slopeLength],
      [0, 0.46 + wallHeight + roofRise / 2, sign * depth / 4],
      roofMat,
      { rotation: [sign * slope, 0, 0] },
    );
    panel.receiveShadow = true;
    for (let row = 0; row < 7; row += 1) {
      const fraction = (row + 0.4) / 7;
      const zOffset = sign * fraction * (depth / 2 + 0.28);
      const yOffset = 0.46 + wallHeight + roofRise * (1 - fraction) + 0.17;
      addBox(
        group,
        [width + 1.16, 0.042, 0.095],
        [0, yOffset, zOffset],
        row % 2 === 0 ? roofMat : shadowWood,
        { rotation: [sign * slope, 0, 0], castShadow: false, receiveShadow: false },
      );
    }
    const fascia = addBox(
      group,
      [width + 1.35, 0.24, 0.3],
      [0, 0.46 + wallHeight + 0.02, sign * (depth / 2 + 0.16)],
      wood,
    );
    fascia.rotation.x = sign * slope;
  }
  const ridge = addCylinder(
    group,
    [0.18, 0.18],
    width + 1.5,
    [0, 0.46 + wallHeight + roofRise + 0.04, 0],
    shadowWood,
    12,
    { rotation: [0, 0, Math.PI / 2] },
  );
  ridge.castShadow = true;

  // Exposed posts and lintels give the front a quiet, lived-in rhythm.
  for (const side of [-1, 1]) {
    for (const zSide of [-1, 1]) {
      addBox(
        group,
        [0.22, wallHeight + 0.12, 0.22],
        [side * (width / 2 - 0.28), 0.46 + wallHeight / 2, zSide * (depth / 2 - 0.22)],
        wood,
      );
    }
  }
  addBox(group, [width + 0.25, 0.22, 0.22], [0, 0.46 + wallHeight - 0.08, depth / 2 - 0.17], wood);
  addBox(group, [width + 0.25, 0.2, 0.22], [0, 0.75, depth / 2 - 0.17], wood);

  // Shoji screens and their fine timber grid.
  const screenWidth = width * (style === 'dojō' ? 0.66 : 0.72);
  const screenHeight = wallHeight * 0.65;
  const frontZ = depth / 2 + 0.045;
  addBox(group, [screenWidth, screenHeight, 0.035], [0, 0.46 + screenHeight / 2 + 0.08, frontZ], shadowWood);
  addBox(
    group,
    [screenWidth - 0.16, screenHeight - 0.14, 0.045],
    [0, 0.46 + screenHeight / 2 + 0.08, frontZ - 0.026],
    material(style === 'dojō' ? '#b7ad91' : '#d8cfb6', { roughness: 1 }),
  );
  const screenY = 0.46 + screenHeight / 2 + 0.08;
  for (let i = -3; i <= 3; i += 1) {
    const xOffset = (screenWidth - 0.12) * (i / 7);
    addBox(group, [0.045, screenHeight - 0.08, 0.055], [xOffset, screenY, frontZ - 0.06], wood, { castShadow: false });
  }
  for (let i = 0; i < 5; i += 1) {
    const yOffset = screenY - screenHeight / 2 + 0.11 + i * ((screenHeight - 0.18) / 4);
    addBox(group, [screenWidth - 0.1, 0.04, 0.055], [0, yOffset, frontZ - 0.06], wood, { castShadow: false });
  }

  if (porch) {
    addBox(group, [width * 0.9, 0.3, 1.6], [0, 0.49, depth / 2 + 0.85], wood);
    addBox(group, [width * 0.46, 0.28, 0.64], [0, 0.28, depth / 2 + 1.88], floor);
    for (let i = -2; i <= 2; i += 1) {
      addBox(group, [0.038, 0.035, 1.35], [i * (width * 0.17), 0.655, depth / 2 + 0.83], shadowWood, { castShadow: false });
    }
  }

  if (style === 'stable') {
    addBox(group, [width * 0.58, 1.0, 0.09], [0, 1.0, depth / 2 + 0.08], wood);
    addBox(group, [width * 0.58, 0.35, 0.13], [0, 0.62, depth / 2 + 0.16], material('#665038'));
    for (let i = -3; i <= 3; i += 1) {
      addBox(group, [0.1, 1.1, 0.12], [i * 0.55, 1.02, depth / 2 + 0.18], shadowWood, { castShadow: false });
    }
    addBox(group, [width * 0.35, 1.4, 0.1], [width * 0.33, 1.12, depth / 2 + 0.08], shadowWood);
  }

  return group;
}

function addEstateGate(scene) {
  const group = new THREE.Group();
  group.position.set(0, terrainHeight(0, 21), 21);
  scene.add(group);
  const timber = material('#493a2c', { roughness: 0.93 });
  const dark = material('#302c26', { roughness: 0.93 });
  for (const x of [-2.8, 2.8]) {
    addBox(group, [0.42, 5.1, 0.42], [x, 2.55, 0], timber);
    addBox(group, [0.78, 0.24, 0.75], [x, 4.82, 0], dark);
  }
  addBox(group, [7.4, 0.48, 0.68], [0, 4.85, 0], timber);
  addBox(group, [8.1, 0.28, 0.94], [0, 5.17, 0], dark);
  addBox(group, [8.65, 0.19, 1.12], [0, 5.37, 0], timber);
  addBox(group, [3.7, 0.16, 0.72], [0, 2.1, 0], dark);
  addBox(group, [2.65, 3.6, 0.16], [0, 1.78, 0.4], timber);
  addBox(group, [0.13, 3.2, 0.24], [0, 1.72, 0.31], dark);
  for (const x of [-1.25, -0.63, 0.63, 1.25]) {
    addBox(group, [0.085, 3.2, 0.21], [x, 1.72, 0.31], dark, { castShadow: false });
  }
  return group;
}

function addFence(scene) {
  const wood = material('#544633', { roughness: 1 });
  const cap = material('#40372c', { roughness: 1 });
  // Back and side runs leave the front gate open.
  for (let x = -23; x <= 23; x += 2.15) {
    for (const z of [-14.5, 21.5]) {
      if (z > 0 && Math.abs(x) < 4.1) continue;
      addBox(scene, [0.15, 1.5, 0.15], [x, 0.75 + terrainHeight(x, z), z], wood);
      addBox(scene, [0.23, 0.13, 0.23], [x, 1.5 + terrainHeight(x, z), z], cap);
    }
  }
  for (const side of [-1, 1]) {
    for (let z = -14.5; z <= 21.5; z += 2.15) {
      addBox(scene, [0.15, 1.5, 0.15], [side * 23, 0.75 + terrainHeight(side * 23, z), z], wood);
      addBox(scene, [0.23, 0.13, 0.23], [side * 23, 1.5 + terrainHeight(side * 23, z), z], cap);
    }
  }
  for (const z of [-13.8, 20.8]) {
    const span = z > 0 ? 18 : 45;
    addBox(scene, [span, 0.14, 0.15], [0, 1.18 + terrainHeight(0, z), z], wood);
    addBox(scene, [span, 0.14, 0.15], [0, 0.58 + terrainHeight(0, z), z], wood);
  }
  for (const side of [-1, 1]) {
    addBox(scene, [0.15, 0.14, 36], [side * 23, 1.18, 3.5], wood);
    addBox(scene, [0.15, 0.14, 36], [side * 23, 0.58, 3.5], wood);
  }
}

function addTorii(scene, x, z, scale = 1) {
  const group = new THREE.Group();
  group.position.set(x, terrainHeight(x, z), z);
  group.scale.setScalar(scale);
  scene.add(group);
  const vermilion = material('#8e4430', { roughness: 0.84 });
  const dark = material('#51352b', { roughness: 0.9 });
  for (const side of [-1, 1]) {
    const post = addBox(group, [0.3, 4.2, 0.3], [side * 2.0, 2.1, 0], vermilion);
    post.rotation.z = side * -0.025;
    addBox(group, [0.43, 0.24, 0.4], [side * 2, 0.2, 0], dark);
  }
  addBox(group, [5.55, 0.34, 0.47], [0, 4.25, 0], vermilion, { rotation: [0, 0, 0.015] });
  addBox(group, [6.2, 0.22, 0.66], [0, 4.51, 0], dark, { rotation: [0, 0, 0.015] });
  addBox(group, [3.0, 0.18, 0.4], [0, 2.9, 0], vermilion);
  return group;
}

function addStoneLantern(scene, x, z, scale = 1) {
  const group = new THREE.Group();
  group.position.set(x, terrainHeight(x, z), z);
  group.scale.setScalar(scale);
  scene.add(group);
  const stone = material('#777867', { roughness: 1 });
  const dark = material('#4e524a', { roughness: 1 });
  addCylinder(group, [0.23, 0.32], 0.55, [0, 0.3, 0], stone, 8);
  addBox(group, [0.68, 0.14, 0.68], [0, 0.63, 0], stone);
  addBox(group, [0.48, 0.52, 0.48], [0, 0.96, 0], dark);
  addBox(group, [0.32, 0.28, 0.32], [0, 0.96, 0], material('#c2a777', { emissive: '#bb8b4e', emissiveIntensity: 0.35 }), { castShadow: false });
  addBox(group, [0.76, 0.16, 0.76], [0, 1.27, 0], stone);
  addBox(group, [0.54, 0.12, 0.54], [0, 1.4, 0], stone);
  return group;
}

function addCherryTree(scene, x, z, scale = 1, flower = '#dba9a1') {
  const group = new THREE.Group();
  group.position.set(x, terrainHeight(x, z), z);
  group.scale.setScalar(scale);
  scene.add(group);
  const bark = material('#4f3e32', { roughness: 1 });
  const blossoms = material(flower, { roughness: 0.88 });
  const deep = material('#9d6f70', { roughness: 0.92 });
  addCylinder(group, [0.27, 0.48], 4.4, [0, 2.2, 0], bark, 9);
  for (const [bx, by, bz, sx, sy, sz] of [
    [-1.3, 3.3, 0.15, -0.42, 0.62, 0.2], [1.25, 3.45, -0.1, 0.43, 0.63, -0.18],
    [-0.1, 3.8, -0.4, -0.1, 0.55, -0.52], [0.1, 3.1, 0.55, 0.1, 0.46, 0.38],
  ]) {
    const branch = addCylinder(group, [0.1, 0.16], 2.35, [bx * 0.43, by - 0.45, bz], bark, 7);
    branch.rotation.z = sx;
    branch.rotation.x = sy - 0.9;
  }
  const clusters = [
    [-1.4, 4.05, 0.25, 1.2], [-0.55, 4.75, -0.15, 1.24], [0.6, 4.3, 0.1, 1.32],
    [1.42, 4.15, -0.2, 1.12], [-0.15, 4.2, 0.95, 1.0], [0.05, 4.95, 0.5, 0.94],
    [-1.05, 3.65, -0.7, 0.92], [1.0, 3.75, 0.72, 0.95],
  ];
  clusters.forEach(([cx, cy, cz, radius], i) => {
    const bloom = addSphere(group, radius, [cx, cy, cz], i % 3 === 0 ? deep : blossoms, [1.04, 0.82, 0.94]);
    bloom.castShadow = false;
  });
  return group;
}

function addPineForest(scene) {
  const random = seededRandom(3017);
  const locations = [];
  for (let i = 0; i < 185; i += 1) {
    const x = (random() * 2 - 1) * 142;
    const z = (random() * 2 - 1) * 142;
    const inEstate = Math.abs(x) < 28 && z > -18 && z < 26;
    const onVillage = Math.abs(x) < 31 && z > 28 && z < 55;
    const onRiver = z > 46 && z < 64 && Math.abs(x) < 55;
    if (inEstate || onVillage || onRiver) continue;
    if (Math.abs(x) < 32 && z > -26 && z < 54) continue;
    locations.push({ x, z, scale: 0.75 + random() * 0.9, lean: (random() - 0.5) * 0.12 });
  }
  const trunkGeo = new THREE.CylinderGeometry(0.12, 0.23, 1, 7);
  const coneGeo = new THREE.ConeGeometry(1, 1, 8);
  const trunks = new THREE.InstancedMesh(trunkGeo, material('#514637', { roughness: 1 }), locations.length);
  const greens = [
    new THREE.InstancedMesh(coneGeo, material('#3e5644', { roughness: 1 }), locations.length),
    new THREE.InstancedMesh(coneGeo, material('#4d664a', { roughness: 1 }), locations.length),
    new THREE.InstancedMesh(coneGeo, material('#5c7350', { roughness: 1 }), locations.length),
  ];
  const helper = new THREE.Object3D();
  locations.forEach((tree, i) => {
    const h = 5.0 * tree.scale;
    const base = terrainHeight(tree.x, tree.z);
    helper.position.set(tree.x, base + h / 2, tree.z);
    helper.rotation.set(0, tree.lean, 0);
    helper.scale.setScalar(tree.scale);
    helper.scale.y = h;
    helper.updateMatrix();
    trunks.setMatrixAt(i, helper.matrix);
    greens.forEach((mesh, tier) => {
      const tierHeight = h * (0.65 - tier * 0.08);
      const width = h * (0.25 - tier * 0.045);
      helper.position.set(tree.x, base + h * (0.4 + tier * 0.19), tree.z);
      helper.rotation.set(0, tree.lean, 0);
      helper.scale.set(width, tierHeight, width);
      helper.updateMatrix();
      mesh.setMatrixAt(i, helper.matrix);
    });
  });
  trunks.castShadow = true;
  trunks.receiveShadow = true;
  greens.forEach((mesh) => { mesh.castShadow = true; mesh.receiveShadow = true; });
  scene.add(trunks, ...greens);
}

function addGrassTufts(scene) {
  const random = seededRandom(6402);
  const count = 1800;
  const geometry = new THREE.ConeGeometry(0.048, 0.34, 4, 1);
  const instanced = new THREE.InstancedMesh(
    geometry,
    material('#6f895b', { roughness: 1, vertexColors: false }),
    count,
  );
  const helper = new THREE.Object3D();
  let index = 0;
  while (index < count) {
    const x = (random() * 2 - 1) * 88;
    const z = (random() * 2 - 1) * 88;
    const estateClearing = Math.abs(x) < 21 && z > -16 && z < 19;
    const road = Math.abs(x) < 3.2 && z > 12 && z < 68;
    const pond = ((x - 8) / 5.2) ** 2 + ((z + 9) / 3.9) ** 2 < 1.1;
    if (estateClearing || road || pond) continue;
    const scale = 0.55 + random() * 1.3;
    helper.position.set(x, terrainHeight(x, z) + 0.11 * scale, z);
    helper.rotation.set((random() - 0.5) * 0.2, random() * TAU, (random() - 0.5) * 0.22);
    helper.scale.set(scale, scale, scale);
    helper.updateMatrix();
    instanced.setMatrixAt(index, helper.matrix);
    index += 1;
  }
  instanced.castShadow = false;
  instanced.receiveShadow = true;
  scene.add(instanced);
}

function addPond(scene) {
  const x = 8;
  const z = -9;
  const bank = material('#5d624d', { roughness: 1 });
  const waterMat = new THREE.MeshPhysicalMaterial({
    color: '#557972', roughness: 0.24, metalness: 0.08, clearcoat: 0.8,
    clearcoatRoughness: 0.18, transparent: true, opacity: 0.94,
  });
  const bankMesh = new THREE.Mesh(new THREE.CircleGeometry(1, 56), bank);
  bankMesh.rotation.x = -Math.PI / 2;
  bankMesh.scale.set(5.25, 3.72, 1);
  bankMesh.position.set(x, 0.03, z);
  bankMesh.receiveShadow = true;
  scene.add(bankMesh);
  const water = new THREE.Mesh(new THREE.CircleGeometry(1, 64), waterMat);
  water.rotation.x = -Math.PI / 2;
  water.scale.set(4.66, 3.15, 1);
  water.position.set(x, 0.11, z);
  water.receiveShadow = true;
  scene.add(water);
  const ringMat = new THREE.MeshBasicMaterial({ color: '#d3d4b5', transparent: true, opacity: 0.2, side: THREE.DoubleSide });
  const ripples = [];
  for (let i = 0; i < 3; i += 1) {
    const ripple = new THREE.Mesh(new THREE.RingGeometry(0.28 + i * 0.32, 0.31 + i * 0.32, 48), ringMat.clone());
    ripple.rotation.x = -Math.PI / 2;
    ripple.position.set(x + (i - 1) * 0.65, 0.135 + i * 0.002, z + (i % 2) * 0.4);
    ripple.scale.set(0.65, 0.42, 1);
    scene.add(ripple);
    ripples.push(ripple);
  }
  const rockMat = material('#77796c', { roughness: 1 });
  const random = seededRandom(72);
  for (let i = 0; i < 38; i += 1) {
    const angle = (i / 38) * TAU + (random() - 0.5) * 0.14;
    const radius = 4.75 + random() * 0.63;
    const rock = new THREE.Mesh(new THREE.DodecahedronGeometry(0.25 + random() * 0.35, 0), rockMat);
    rock.position.set(x + Math.cos(angle) * radius, 0.12 + random() * 0.08, z + Math.sin(angle) * radius * 0.67);
    rock.rotation.set(random() * 0.4, random() * TAU, random() * 0.3);
    rock.scale.set(1.2, 0.68, 0.9);
    rock.castShadow = true;
    rock.receiveShadow = true;
    scene.add(rock);
  }
  const lilyMat = material('#637d5a', { roughness: 0.9 });
  for (const [lx, lz, s] of [[6.2, -8.3, 0.52], [9.2, -10.5, 0.42], [7.2, -10.4, 0.35]]) {
    const lily = new THREE.Mesh(new THREE.CircleGeometry(0.48, 16), lilyMat);
    lily.rotation.x = -Math.PI / 2;
    lily.rotation.z = 0.17;
    lily.scale.set(s * 1.3, s, 1);
    lily.position.set(lx, 0.14, lz);
    scene.add(lily);
  }
  return { ripples };
}

function addRiverAndBridge(scene) {
  const riverGeometry = new THREE.PlaneGeometry(180, 17, 64, 8);
  riverGeometry.rotateX(-Math.PI / 2);
  const positions = riverGeometry.attributes.position;
  for (let i = 0; i < positions.count; i += 1) {
    const x = positions.getX(i);
    const z = positions.getZ(i);
    positions.setY(i, terrainHeight(x, z) + 0.11 + Math.sin(x * 0.35 + z * 0.8) * 0.025);
  }
  riverGeometry.computeVertexNormals();
  const river = new THREE.Mesh(
    riverGeometry,
    new THREE.MeshPhysicalMaterial({
      color: '#607f79', roughness: 0.22, metalness: 0.06,
      clearcoat: 0.88, clearcoatRoughness: 0.16, transparent: true, opacity: 0.94,
      side: THREE.DoubleSide,
    }),
  );
  river.receiveShadow = true;
  scene.add(river);

  const bridge = new THREE.Group();
  bridge.position.set(0, terrainHeight(0, 51), 51);
  scene.add(bridge);
  const wood = material('#654b35', { roughness: 0.9 });
  const planks = material('#85694b', { roughness: 0.92 });
  const rail = material('#493a2e', { roughness: 0.9 });
  addBox(bridge, [6.2, 0.38, 14], [0, 1.23, 0], wood);
  for (let i = -7; i <= 7; i += 1) {
    addBox(bridge, [0.37, 0.035, 13.7], [i * 0.41, 1.45, 0], i % 2 === 0 ? planks : wood, { castShadow: false });
  }
  for (const side of [-1, 1]) {
    addBox(bridge, [0.18, 0.22, 14.3], [side * 3.12, 1.45, 0], rail);
    for (const z of [-6, -3, 0, 3, 6]) {
      addBox(bridge, [0.22, 1.12, 0.22], [side * 3.05, 1.98, z], rail);
    }
    addBox(bridge, [0.28, 0.2, 14.2], [side * 3.05, 2.55, 0], rail);
  }
  for (const z of [-6.4, 6.4]) {
    addBox(bridge, [6.5, 0.18, 0.26], [0, 2.54, z], rail);
  }
  // Pale stone abutments rise out of the water on either bank.
  const stone = material('#777769', { roughness: 1 });
  for (const z of [-6.9, 6.9]) {
    addBox(bridge, [7.2, 0.82, 0.8], [0, 0.64, z], stone);
  }
  return bridge;
}

function addVillage(scene) {
  addHouse(scene, { x: -19, z: 39, width: 9, depth: 7, wallHeight: 2.45, roofRise: 1.5, plaster: '#c8c1a9', timber: '#594534', roof: '#3b423d', porch: true, style: 'residence' });
  addHouse(scene, { x: 21, z: 37, width: 10, depth: 8, wallHeight: 2.5, roofRise: 1.55, plaster: '#c9c0a8', timber: '#574332', roof: '#343b38', porch: true, style: 'residence' });
  addHouse(scene, { x: -28, z: 47, width: 8, depth: 6.5, wallHeight: 2.3, roofRise: 1.4, plaster: '#bdb7a1', timber: '#524230', roof: '#4a4a3f', porch: false, style: 'residence' });
  addHouse(scene, { x: 31, z: 48, width: 8, depth: 6.5, wallHeight: 2.35, roofRise: 1.45, plaster: '#d0c5aa', timber: '#5c4432', roof: '#39413c', porch: false, style: 'residence' });
  addRibbonPath(scene, [[0, 20], [0, 28], [1, 36], [-2, 43], [0, 53]], 4.5, '#9d8d6f');
  addRibbonPath(scene, [[-1, 40], [-10, 40], [-17, 39]], 2.2, '#a08c69');
  addRibbonPath(scene, [[1, 39], [12, 38], [19, 37]], 2.2, '#a08c69');
  addRibbonPath(scene, [[-2, 43], [-15, 46], [-27, 47]], 1.8, '#a08c69');
  addRibbonPath(scene, [[0, 45], [15, 47], [29, 48]], 1.8, '#a08c69');
  addCherryTree(scene, -25, 32, 0.85, '#d5a3a0');
  addCherryTree(scene, 28, 32, 0.9, '#dbaea3');
  addStoneLantern(scene, -13, 36, 0.64);
  addStoneLantern(scene, 13, 35, 0.65);
}

function addStableHorse(scene, x, z) {
  const group = new THREE.Group();
  group.position.set(x, terrainHeight(x, z), z);
  scene.add(group);
  const coat = material('#665141', { roughness: 0.91 });
  const dark = material('#332c26', { roughness: 0.86 });
  const mane = material('#2d2925', { roughness: 1 });
  addSphere(group, 0.54, [0, 1.0, 0], coat, [1.28, 0.75, 0.68]);
  addSphere(group, 0.33, [0.68, 1.49, -0.02], coat, [0.72, 1.2, 0.62]);
  addSphere(group, 0.29, [0.97, 1.85, -0.05], coat, [0.72, 0.82, 0.69]);
  addSphere(group, 0.2, [1.15, 1.62, -0.02], coat, [0.8, 0.45, 0.65]);
  addSphere(group, 0.26, [-0.52, 1.27, 0], mane, [1.1, 0.57, 0.62]);
  for (const side of [-1, 1]) {
    const eye = addSphere(group, 0.045, [1.02, 1.94, side * 0.21], dark, [1, 0.85, 0.7]);
    eye.castShadow = false;
    addSphere(group, 0.055, [1.33, 1.68, side * 0.12], dark, [1.3, 0.65, 0.8], { castShadow: false });
  }
  for (const lx of [-0.38, 0.37]) {
    for (const side of [-1, 1]) {
      const leg = addCylinder(group, [0.1, 0.13], 0.78, [lx, 0.43, side * 0.23], coat, 9);
      leg.rotation.z = lx < 0 ? -0.08 : 0.06;
      addSphere(group, 0.12, [lx, 0.1, side * 0.23], dark, [1.2, 0.44, 1.2]);
    }
  }
  const tail = addCylinder(group, [0.06, 0.13], 0.75, [-0.95, 1.0, 0.02], mane, 8);
  tail.rotation.z = 0.28;
}

function addSegment(parent, start, end, radiusTop, radiusBottom, mat) {
  const a = new THREE.Vector3(...start);
  const b = new THREE.Vector3(...end);
  const direction = new THREE.Vector3().subVectors(b, a);
  const mesh = new THREE.Mesh(
    new THREE.CylinderGeometry(radiusTop, radiusBottom, direction.length(), 10),
    mat,
  );
  mesh.position.copy(a).add(b).multiplyScalar(0.5);
  mesh.quaternion.setFromUnitVectors(new THREE.Vector3(0, 1, 0), direction.normalize());
  mesh.castShadow = true;
  mesh.receiveShadow = true;
  parent.add(mesh);
  return mesh;
}

function createCharacter(config) {
  const {
    name, palette, height = 1.5, hairStyle = 'topknot', age = 'adult',
  } = config;
  const root = new THREE.Group();
  root.name = name;
  root.position.set(config.x ?? 0, terrainHeight(config.x ?? 0, config.z ?? 0), config.z ?? 0);
  root.scale.setScalar(height / 1.52);

  const cloth = material(palette.cloth, { roughness: 0.91 });
  const under = material(palette.under ?? '#343a37', { roughness: 0.94 });
  const lower = material(palette.lower ?? '#303432', { roughness: 0.96 });
  const obi = material(palette.obi ?? '#8f5945', { roughness: 0.83 });
  const collar = material(palette.collar ?? '#d0b991', { roughness: 0.9 });
  const skin = material(palette.skin ?? '#c99272', { roughness: 0.79 });
  const hair = material(palette.hair ?? '#272522', { roughness: 0.95 });
  const sandal = material('#392f29', { roughness: 0.92 });

  const rig = new THREE.Group();
  root.add(rig);
  const body = new THREE.Group();
  rig.add(body);

  const hakama = new THREE.Mesh(new THREE.CylinderGeometry(0.2, 0.31, 0.48, 12), lower);
  hakama.position.y = 0.34;
  hakama.castShadow = true;
  hakama.receiveShadow = true;
  body.add(hakama);
  const robe = new THREE.Mesh(new THREE.CylinderGeometry(0.205, 0.32, 0.76, 14), cloth);
  robe.position.y = 0.67;
  robe.castShadow = true;
  robe.receiveShadow = true;
  body.add(robe);
  const obiBand = new THREE.Mesh(new THREE.CylinderGeometry(0.235, 0.255, 0.125, 14), obi);
  obiBand.position.y = 0.56;
  obiBand.castShadow = true;
  body.add(obiBand);
  addBox(body, [0.1, 0.31, 0.045], [0.12, 0.56, -0.241], collar, { castShadow: false });
  const crossedCollar = addBox(body, [0.09, 0.38, 0.046], [-0.055, 0.79, -0.23], collar, { castShadow: false });
  crossedCollar.rotation.z = -0.22;
  const crossedCollarB = addBox(body, [0.09, 0.36, 0.048], [0.035, 0.79, -0.235], under, { castShadow: false });
  crossedCollarB.rotation.z = 0.22;

  const legs = [];
  for (const side of [-1, 1]) {
    const legPivot = new THREE.Group();
    legPivot.position.set(side * 0.125, 0.4, 0.01);
    body.add(legPivot);
    addSegment(legPivot, [0, -0.01, 0], [side * 0.012, -0.22, 0], 0.115, 0.105, lower);
    addSegment(legPivot, [side * 0.012, -0.21, 0], [side * 0.02, -0.39, 0], 0.09, 0.075, under);
    addSphere(legPivot, 0.095, [side * 0.02, -0.39, -0.025], skin, [0.78, 0.6, 1.4], { castShadow: false });
    addBox(legPivot, [0.17, 0.065, 0.26], [side * 0.02, -0.45, -0.05], sandal);
    legs.push(legPivot);
  }

  const arms = [];
  for (const side of [-1, 1]) {
    const armPivot = new THREE.Group();
    armPivot.position.set(side * 0.22, 0.92, 0);
    body.add(armPivot);
    addSphere(armPivot, 0.17, [side * 0.045, -0.1, 0], cloth, [0.9, 1.15, 1.0]);
    addSegment(armPivot, [side * 0.045, -0.09, 0], [side * 0.085, -0.28, -0.005], 0.12, 0.105, cloth);
    addSegment(armPivot, [side * 0.085, -0.28, -0.005], [side * 0.12, -0.46, -0.045], 0.085, 0.07, under);
    addSphere(armPivot, 0.075, [side * 0.12, -0.49, -0.05], skin, [0.86, 1.05, 0.88], { castShadow: false });
    arms.push(armPivot);
  }

  const head = new THREE.Group();
  head.position.set(0, 1.19, -0.005);
  body.add(head);
  const face = new THREE.Mesh(new THREE.SphereGeometry(0.178, 22, 18), skin);
  face.scale.set(0.96, 1.13, 0.88);
  face.castShadow = true;
  face.receiveShadow = true;
  head.add(face);
  const hairCap = new THREE.Mesh(new THREE.SphereGeometry(0.184, 20, 16, 0, TAU, 0, Math.PI * 0.62), hair);
  hairCap.scale.set(1.03, 0.91, 1.01);
  hairCap.position.set(0, 0.055, 0.012);
  hairCap.castShadow = true;
  head.add(hairCap);
  const fringe = addBox(head, [0.27, 0.085, 0.09], [0, 0.09, -0.135], hair, { castShadow: true });
  fringe.rotation.x = -0.12;
  if (hairStyle === 'topknot') {
    addSphere(head, 0.105, [0, 0.22, 0.025], hair, [0.73, 0.78, 0.76]);
    const tie = addBox(head, [0.12, 0.045, 0.1], [0, 0.17, 0.03], obi, { castShadow: false });
    tie.rotation.z = 0.06;
  } else if (hairStyle === 'bun') {
    addSphere(head, 0.09, [-0.16, 0.03, 0.02], hair, [0.86, 0.9, 0.8]);
    addSphere(head, 0.09, [0.16, 0.03, 0.02], hair, [0.86, 0.9, 0.8]);
    addBox(head, [0.08, 0.28, 0.085], [0, 0.06, 0.12], hair, { castShadow: false });
  } else if (hairStyle === 'silver') {
    addSphere(head, 0.09, [0, 0.2, 0.025], hair, [0.72, 0.78, 0.75]);
  } else if (hairStyle === 'side-tie') {
    addSphere(head, 0.09, [0.17, -0.04, 0.01], hair, [0.8, 0.82, 0.78]);
    const ribbon = addBox(head, [0.16, 0.045, 0.06], [0.19, -0.04, -0.01], obi, { castShadow: false });
    ribbon.rotation.z = 0.16;
  }

  const eyeMat = material('#292521', { roughness: 0.55 });
  for (const side of [-1, 1]) {
    addSphere(head, 0.021, [side * 0.06, -0.005, -0.154], eyeMat, [0.9, 0.67, 0.5], { castShadow: false });
    const brow = addBox(head, [0.053, 0.014, 0.018], [side * 0.06, 0.043, -0.154], hair, { castShadow: false });
    brow.rotation.z = side * 0.08;
  }
  addSphere(head, 0.023, [0, -0.054, -0.169], skin, [0.72, 0.75, 0.65], { castShadow: false });
  addBox(head, [0.05, 0.012, 0.014], [0, -0.104, -0.159], material('#805547'), { castShadow: false });

  let bokken = null;
  if (name === 'Haruto') {
    bokken = new THREE.Group();
    const woodMat = material('#9a734d', { roughness: 0.9 });
    const gripMat = material('#493c30', { roughness: 0.96 });
    const blade = addCylinder(bokken, [0.027, 0.035], 0.76, [0, 0.12, 0], woodMat, 8, { castShadow: true });
    blade.rotation.z = -0.12;
    addCylinder(bokken, [0.055, 0.055], 0.045, [0, -0.25, 0], gripMat, 8, { castShadow: false });
    addCylinder(bokken, [0.031, 0.031], 0.2, [0, -0.36, 0], gripMat, 8, { castShadow: false });
    bokken.position.set(0.13, -0.45, -0.08);
    bokken.rotation.z = 0.15;
    arms[1].add(bokken);
    bokken.visible = false;
  }

  const step = Math.random() * TAU;
  return {
    root,
    rig,
    body,
    head,
    arms,
    legs,
    bokken,
    update(time, moving, swing = 0) {
      const walk = moving ? time * 9.2 : time * 1.2;
      const amount = moving ? 0.74 : 0.08;
      this.body.position.y = Math.abs(Math.sin(walk + step)) * (moving ? 0.036 : 0.012);
      this.body.rotation.z = Math.sin(time * 1.35 + step) * 0.008;
      this.head.rotation.z = Math.sin(time * 0.82 + step * 1.7) * 0.018;
      this.arms.forEach((arm, index) => {
        const side = index === 0 ? -1 : 1;
        arm.rotation.x = Math.sin(walk + (index * Math.PI) + step) * amount * 0.48;
        arm.rotation.z = side * (moving ? 0.055 : 0.018) + (index === 1 ? swing : 0);
      });
      this.legs.forEach((leg, index) => {
        leg.rotation.x = Math.sin(walk + index * Math.PI + step) * amount * 0.66;
      });
    },
  };
}

function addSky(scene) {
  const sky = new THREE.Mesh(
    new THREE.SphereGeometry(250, 36, 24),
    new THREE.ShaderMaterial({
      side: THREE.BackSide,
      depthWrite: false,
      uniforms: {
        zenith: { value: new THREE.Color('#71898a') },
        horizon: { value: new THREE.Color('#d6d5c4') },
        low: { value: new THREE.Color('#aab8a7') },
      },
      vertexShader: `
        varying float vHeight;
        void main() {
          vHeight = normalize(position).y;
          gl_Position = projectionMatrix * modelViewMatrix * vec4(position, 1.0);
        }
      `,
      fragmentShader: `
        uniform vec3 zenith;
        uniform vec3 horizon;
        uniform vec3 low;
        varying float vHeight;
        void main() {
          float upper = smoothstep(-0.12, 0.72, vHeight);
          float lower = smoothstep(-0.55, 0.04, vHeight);
          vec3 color = mix(low, horizon, lower);
          color = mix(color, zenith, upper);
          gl_FragColor = vec4(color, 1.0);
        }
      `,
    }),
  );
  scene.add(sky);
  return sky;
}

function addSakuraPetals(scene) {
  const random = seededRandom(456);
  const petals = [];
  const petalMat = new THREE.MeshStandardMaterial({ color: '#e1b6ad', roughness: 0.72, side: THREE.DoubleSide, transparent: true, opacity: 0.82 });
  for (let i = 0; i < 22; i += 1) {
    const petal = new THREE.Mesh(new THREE.SphereGeometry(0.075, 8, 6), petalMat);
    petal.scale.set(1.2, 0.45, 0.56);
    petal.position.set((random() - 0.5) * 30, 1.2 + random() * 4.8, (random() - 0.5) * 28 - 2);
    petal.rotation.set(random() * TAU, random() * TAU, random() * TAU);
    petal.castShadow = false;
    scene.add(petal);
    petals.push({ mesh: petal, offset: random() * TAU, speed: 0.25 + random() * 0.34 });
  }
  return petals;
}

function addFireflyLight(scene, x, y, z, color, intensity, distance) {
  const light = new THREE.PointLight(color, intensity, distance, 2);
  light.position.set(x, y, z);
  scene.add(light);
  return light;
}

export function createWorld(host, callbacks = {}) {
  const scene = new THREE.Scene();
  const fallbackColor = new THREE.Color('#b8c6b4');
  scene.background = fallbackColor;
  scene.fog = new THREE.FogExp2('#b8c6b4', 0.0062);
  const fallbackSky = addSky(scene);
  const panorama = new THREE.TextureLoader().load(
    '/assets/hoshina-valley.jpg',
    (texture) => {
      texture.colorSpace = THREE.SRGBColorSpace;
      texture.mapping = THREE.EquirectangularReflectionMapping;
      scene.background = texture;
      scene.environment = texture;
      scene.environmentIntensity = 0.28;
      fallbackSky.visible = false;
    },
    undefined,
    () => {
      scene.background = fallbackColor;
      fallbackSky.visible = true;
    },
  );

  const renderer = new THREE.WebGLRenderer({ antialias: true, alpha: false, powerPreference: 'high-performance' });
  renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.8));
  renderer.setSize(host.clientWidth || window.innerWidth, host.clientHeight || window.innerHeight);
  renderer.outputColorSpace = THREE.SRGBColorSpace;
  renderer.toneMapping = THREE.ACESFilmicToneMapping;
  renderer.toneMappingExposure = 1.08;
  renderer.shadowMap.enabled = true;
  renderer.shadowMap.type = THREE.PCFSoftShadowMap;
  renderer.domElement.className = 'world-canvas';
  renderer.domElement.setAttribute('aria-label', 'Interactive 3D view of Haruto’s family estate');
  renderer.domElement.style.touchAction = 'none';
  host.appendChild(renderer.domElement);

  const camera = new THREE.PerspectiveCamera(48, (host.clientWidth || window.innerWidth) / (host.clientHeight || window.innerHeight), 0.1, 420);
  const hemisphere = new THREE.HemisphereLight('#e5ead7', '#566044', 1.75);
  scene.add(hemisphere);
  const ambient = new THREE.AmbientLight('#fff1dc', 0.42);
  scene.add(ambient);
  const sun = new THREE.DirectionalLight('#ffdfb0', 3.2);
  sun.position.set(-37, 58, 28);
  sun.castShadow = true;
  sun.shadow.mapSize.set(2048, 2048);
  sun.shadow.camera.left = -54;
  sun.shadow.camera.right = 54;
  sun.shadow.camera.top = 54;
  sun.shadow.camera.bottom = -54;
  sun.shadow.camera.near = 1;
  sun.shadow.camera.far = 160;
  sun.shadow.bias = -0.0002;
  sun.shadow.normalBias = 0.025;
  scene.add(sun);
  sun.target.position.set(0, 0, 0);
  scene.add(sun.target);

  addTerrain(scene);
  addPineForest(scene);
  addGrassTufts(scene);

  // The family compound: dark timber, pale plaster, cedar and rain-dark tile.
  addHouse(scene, { x: 0, z: -18, width: 16.5, depth: 9.2, wallHeight: 3.18, roofRise: 2.05, plaster: '#d0c9b4', timber: '#493b30', roof: '#323a39', porch: true });
  addHouse(scene, { x: -12.2, z: -4.1, width: 11.3, depth: 8.2, wallHeight: 2.68, roofRise: 1.65, plaster: '#c6c0ab', timber: '#44382c', roof: '#313a38', porch: true, style: 'dojō' });
  addHouse(scene, { x: 17.2, z: -7.3, width: 8, depth: 7.2, wallHeight: 2.5, roofRise: 1.55, plaster: '#c1b9a2', timber: '#4d3e30', roof: '#303735', porch: false, style: 'stable' });
  addEstateGate(scene);
  addFence(scene);

  // Courtyard paths and the old road out toward the river settlement.
  addRibbonPath(scene, [[0, 57], [1, 43], [0, 32], [0, 21], [0, 14], [0.5, 9], [0, 4], [0, -2], [0, -9], [0, -13]], 3.2, '#9d8c6e');
  addRibbonPath(scene, [[0, 8], [-3.8, 4.5], [-7.5, 1.1], [-10.7, -0.2]], 2.3, '#a29270');
  addRibbonPath(scene, [[0, -8], [4.2, -8.5], [9.4, -9.0]], 2.0, '#9b8d70');
  addRibbonPath(scene, [[2, -12], [4, -13], [8, -13]], 1.7, '#a49475');
  addVillage(scene);

  // Small shrine beneath the cedar trees, with a local offering bell.
  addTorii(scene, 17.8, 3.8, 0.83);
  addHouse(scene, { x: 17.8, z: 0.5, width: 3.6, depth: 2.8, wallHeight: 1.55, roofRise: 0.96, plaster: '#987a5a', timber: '#4b382b', roof: '#333937', porch: false });
  addStoneLantern(scene, 14.4, 5.4, 0.8);
  addStoneLantern(scene, 21.0, 5.4, 0.8);
  addBox(scene, [0.12, 0.55, 0.12], [17.8, 2.1, 2.25], material('#67533d'), { castShadow: true });
  addBox(scene, [0.56, 0.12, 0.34], [17.8, 2.35, 2.25], material('#b48e55'), { castShadow: true });

  const pond = addPond(scene);
  addCherryTree(scene, 11.4, -4.8, 0.96, '#d7aaa5');
  addCherryTree(scene, -20.4, -10.8, 1.1, '#d2a59d');
  addStoneLantern(scene, 4.0, -6.7, 0.8);
  addStoneLantern(scene, 12.6, -12.0, 0.75);

  // A few native stones, stepping over the edge of the courtyard.
  const stoneMat = material('#707364', { roughness: 1 });
  const stepping = [[-2.8, 7], [-4.2, 5.7], [-5.5, 4.3], [-6.8, 2.9], [-8.1, 1.5]];
  stepping.forEach(([x, z], i) => {
    const stone = new THREE.Mesh(new THREE.DodecahedronGeometry(0.4, 0), stoneMat);
    stone.position.set(x, terrainHeight(x, z) + 0.12, z);
    stone.rotation.set(0.12, i * 0.6, 0.1);
    stone.scale.set(1.5, 0.35, 0.94);
    stone.receiveShadow = true;
    stone.castShadow = true;
    scene.add(stone);
  });

  addStableHorse(scene, 17.0, -2.5);
  addRiverAndBridge(scene);

  // Soft points of warm light make the estate read as a home, not a museum.
  addFireflyLight(scene, 10.5, 2.2, -8.8, '#f4cf91', 1.5, 12);
  addFireflyLight(scene, 17.8, 2.2, 1.5, '#e2b66f', 1.15, 10);
  const petals = addSakuraPetals(scene);

  const characters = {
    Haruto: createCharacter({
      name: 'Haruto', x: 0, z: 9, height: 1.28, age: 'child', hairStyle: 'topknot',
      palette: { cloth: '#36545a', lower: '#39443f', under: '#33403e', obi: '#956347', collar: '#d5c7a9', hair: '#292521', skin: '#c99476' },
    }),
    Renji: createCharacter({
      name: 'Renji', x: -8.8, z: 1.8, height: 1.61, age: 'teen', hairStyle: 'topknot',
      palette: { cloth: '#586f7a', lower: '#344149', under: '#3f4c4d', obi: '#8b503b', collar: '#d8c9a9', hair: '#282623', skin: '#c58d6d' },
    }),
    Hana: createCharacter({
      name: 'Hana', x: 4.35, z: -5.8, height: 1.2, age: 'child', hairStyle: 'side-tie',
      palette: { cloth: '#c9896d', lower: '#65705e', under: '#4b5448', obi: '#a64f3c', collar: '#e3cfaa', hair: '#2d2825', skin: '#d4a181' },
    }),
    Chiyo: createCharacter({
      name: 'Chiyo', x: 2.7, z: -11.75, height: 1.58, age: 'adult', hairStyle: 'bun',
      palette: { cloth: '#748778', lower: '#4a544b', under: '#465249', obi: '#a8794d', collar: '#d9c8a8', hair: '#292724', skin: '#d0a080' },
    }),
    Masanori: createCharacter({
      name: 'Masanori', x: 14.7, z: -2.0, height: 1.73, age: 'adult', hairStyle: 'topknot',
      palette: { cloth: '#3e4946', lower: '#343a36', under: '#2f3634', obi: '#795541', collar: '#c6b390', hair: '#211f1c', skin: '#bd896c' },
    }),
    Genzō: createCharacter({
      name: 'Genzō', x: 12.2, z: -5.4, height: 1.56, age: 'elder', hairStyle: 'silver',
      palette: { cloth: '#78725f', lower: '#4c514a', under: '#53554c', obi: '#87694a', collar: '#d6c6a5', hair: '#888579', skin: '#b98d72' },
    }),
  };
  Object.values(characters).forEach((character) => {
    character.root.traverse((object) => {
      if (object.isMesh) {
        object.castShadow = object.castShadow ?? true;
        object.receiveShadow = object.receiveShadow ?? true;
      }
    });
    scene.add(character.root);
  });
  characters.Renji.root.rotation.y = 0.8;
  characters.Hana.root.rotation.y = -0.6;
  characters.Chiyo.root.rotation.y = -0.2;
  characters.Masanori.root.rotation.y = Math.PI * 0.82;
  characters.Genzō.root.rotation.y = -0.9;

  const interactables = [
    { id: 'renji', character: 'Renji', label: 'Talk to Renji', type: 'person', range: 3.4 },
    { id: 'hana', character: 'Hana', label: 'Talk to Hana', type: 'person', range: 3.4 },
    { id: 'chiyo', character: 'Chiyo', label: 'Talk to Chiyo', type: 'person', range: 3.4 },
    { id: 'masanori', character: 'Masanori', label: 'Talk to your father', type: 'person', range: 3.4 },
    { id: 'genzo', character: 'Genzō', label: 'Talk to Genzō', type: 'person', range: 3.4 },
    { id: 'shrine', position: new THREE.Vector3(17.8, terrainHeight(17.8, 2.25), 2.25), label: 'Examine the shrine bell', type: 'look', range: 2.8 },
    { id: 'bridge', position: new THREE.Vector3(0, terrainHeight(0, 51), 51), label: 'Look out over the old bridge', type: 'look', range: 3.6 },
  ];

  const markers = new Map();
  for (const item of interactables) {
    const marker = new THREE.Group();
    const gold = material('#d6b77b', { color: '#dfc48f', emissive: '#ae793d', emissiveIntensity: 0.3, roughness: 0.45 });
    const diamond = new THREE.Mesh(new THREE.OctahedronGeometry(0.14, 0), gold);
    diamond.position.y = 2.5;
    const line = new THREE.Mesh(new THREE.CylinderGeometry(0.012, 0.012, 0.42, 6), gold);
    line.position.y = 2.19;
    const ring = new THREE.Mesh(
      new THREE.TorusGeometry(0.24, 0.012, 5, 24),
      new THREE.MeshBasicMaterial({ color: '#e0c17f', transparent: true, opacity: 0.5 }),
    );
    ring.rotation.x = Math.PI / 2;
    ring.position.y = 2.03;
    marker.add(diamond, line, ring);
    marker.visible = false;
    scene.add(marker);
    markers.set(item.id, marker);
  }

  const cameraState = { yaw: 0, pitch: 0.29, distance: 9.2, targetHeight: 1.0 };
  let activeMarkerId = null;
  let nearestId = null;
  let elapsed = 0;
  let swingRemaining = 0;
  let pointerDown = false;
  let previousX = 0;
  let previousY = 0;
  const pointer = renderer.domElement;
  const onPointerDown = (event) => {
    if (event.button !== 0) return;
    pointerDown = true;
    previousX = event.clientX;
    previousY = event.clientY;
    pointer.setPointerCapture?.(event.pointerId);
  };
  const onPointerMove = (event) => {
    if (!pointerDown) return;
    const dx = event.clientX - previousX;
    const dy = event.clientY - previousY;
    previousX = event.clientX;
    previousY = event.clientY;
    cameraState.yaw -= dx * 0.0042;
    cameraState.pitch = clamp(cameraState.pitch + dy * 0.0022, 0.14, 0.58);
  };
  const onPointerUp = () => { pointerDown = false; };
  const onContextMenu = (event) => event.preventDefault();
  pointer.addEventListener('pointerdown', onPointerDown);
  pointer.addEventListener('pointermove', onPointerMove);
  pointer.addEventListener('pointerup', onPointerUp);
  pointer.addEventListener('pointercancel', onPointerUp);
  pointer.addEventListener('contextmenu', onContextMenu);

  const resizeObserver = new ResizeObserver(() => {
    const width = host.clientWidth || window.innerWidth;
    const height = host.clientHeight || window.innerHeight;
    camera.aspect = width / height;
    camera.updateProjectionMatrix();
    renderer.setSize(width, height, false);
    renderer.setPixelRatio(Math.min(window.devicePixelRatio || 1, 1.8));
  });
  resizeObserver.observe(host);

  const player = characters.Haruto;
  const obstacles = [
    { x: 0, z: -18, rx: 8.7, rz: 5.1 },
    { x: -12.2, z: -4.1, rx: 5.7, rz: 4.0 },
    { x: 17.2, z: -7.3, rx: 4.25, rz: 3.7 },
    { x: 8, z: -9, rx: 4.45, rz: 2.9 },
  ];

  const world = {
    scene,
    camera,
    renderer,
    characters,
    player,
    update(delta, input = {}) {
      const dt = Math.min(delta, 0.045);
      elapsed += dt;
      const previous = player.root.position.clone();
      let moving = false;
      const cameraActive = input.cameraEnabled ?? input.enabled;
      if (cameraActive) {
        if (input.lookX) cameraState.yaw -= input.lookX * 2.1 * dt;
        if (input.lookY) cameraState.pitch = clamp(cameraState.pitch + input.lookY * 1.1 * dt, 0.14, 0.58);
      }
      if (input.enabled) {
        const digitalForward = (input.forward ? 1 : 0) - (input.backward ? 1 : 0);
        const digitalSide = (input.right ? 1 : 0) - (input.left ? 1 : 0);
        const rawForward = Math.abs(input.moveY || 0) > 0.01 ? input.moveY : digitalForward;
        const rawSide = Math.abs(input.moveX || 0) > 0.01 ? input.moveX : digitalSide;
        const rawLength = Math.hypot(rawForward, rawSide);
        if (rawLength > 0.01) {
          moving = true;
          const magnitude = Math.min(1, rawLength);
          const forwardAxis = rawForward / rawLength;
          const sideAxis = rawSide / rawLength;
          const speed = (input.run ? 5.3 : 3.15) * magnitude;
          const forward = new THREE.Vector3(-Math.sin(cameraState.yaw), 0, -Math.cos(cameraState.yaw));
          const right = new THREE.Vector3(Math.cos(cameraState.yaw), 0, -Math.sin(cameraState.yaw));
          const movement = forward.multiplyScalar(forwardAxis).add(right.multiplyScalar(sideAxis)).normalize();
          const nextX = player.root.position.x + movement.x * speed * dt;
          const nextZ = player.root.position.z + movement.z * speed * dt;
          player.root.position.x = nextX;
          player.root.position.z = nextZ;
          player.root.rotation.y = Math.atan2(-movement.x, -movement.z);
          const collision = obstacles.some((obstacle) => (
            ((nextX - obstacle.x) / obstacle.rx) ** 2 + ((nextZ - obstacle.z) / obstacle.rz) ** 2 < 1
          ));
          if (collision) {
            player.root.position.x = previous.x;
            player.root.position.z = previous.z;
          }
          player.root.position.x = clamp(player.root.position.x, -74, 74);
          player.root.position.z = clamp(player.root.position.z, -96, 122);
        }
      }
      player.root.position.y = terrainHeight(player.root.position.x, player.root.position.z);
      if (swingRemaining > 0) swingRemaining = Math.max(0, swingRemaining - dt);
      const swing = swingRemaining > 0 ? Math.sin((1 - swingRemaining / 0.42) * Math.PI) * 0.86 : 0;
      player.update(elapsed, moving, swing);
      Object.entries(characters).forEach(([name, character]) => {
        if (name !== 'Haruto') character.update(elapsed + name.length, false, 0);
        character.root.position.y = terrainHeight(character.root.position.x, character.root.position.z);
      });
      if (player.bokken) player.bokken.visible = Boolean(input.bokken);

      for (const [id, marker] of markers.entries()) {
        if (!marker.visible) continue;
        const item = interactables.find((entry) => entry.id === id);
        const position = item.character ? characters[item.character].root.position : item.position;
        marker.position.set(position.x, position.y + (item.character ? 0 : 0), position.z);
        marker.children[0].rotation.y += dt * 1.3;
        marker.children[0].position.y = 2.45 + Math.sin(elapsed * 2.2) * 0.08;
        marker.children[2].rotation.z += dt * 0.6;
      }
      if (activeMarkerId) {
        const marker = markers.get(activeMarkerId);
        if (marker) marker.visible = true;
      }

      const cameraDistance = cameraState.distance;
      const target = new THREE.Vector3(player.root.position.x, player.root.position.y + cameraState.targetHeight, player.root.position.z);
      const horizontal = cameraDistance * Math.cos(cameraState.pitch);
      const desiredCamera = new THREE.Vector3(
        target.x + Math.sin(cameraState.yaw) * horizontal,
        target.y + cameraDistance * Math.sin(cameraState.pitch) + 1.1,
        target.z + Math.cos(cameraState.yaw) * horizontal,
      );
      camera.position.lerp(desiredCamera, 1 - Math.exp(-dt * 4.5));
      camera.lookAt(target);

      const nearest = this.getNearest();
      const nextId = input.enabled ? nearest?.id ?? null : null;
      if (nextId !== nearestId) {
        nearestId = nextId;
        callbacks.onNearby?.(nextId ? nearest : null);
      }

      pond.ripples.forEach((ripple, i) => {
        const phase = (elapsed * 0.17 + i / 3) % 1;
        ripple.scale.set(0.45 + phase * 1.35, 0.28 + phase * 0.8, 1);
        ripple.material.opacity = (1 - phase) * 0.22;
      });
      petals.forEach(({ mesh, offset, speed }) => {
        mesh.position.x += Math.sin(elapsed * speed + offset) * dt * 0.13;
        mesh.position.y -= dt * speed * 0.34;
        mesh.position.z += Math.cos(elapsed * speed * 0.8 + offset) * dt * 0.1;
        mesh.rotation.x += dt * speed;
        mesh.rotation.z += dt * speed * 0.8;
        if (mesh.position.y < 0.15) {
          mesh.position.y = 4.8 + (offset % 1) * 1.8;
          mesh.position.x = (Math.sin(offset * 5.4) * 0.5) * 24;
          mesh.position.z = -2 + Math.cos(offset * 7.2) * 16;
        }
      });
      renderer.render(scene, camera);
    },
    getNearest() {
      let nearest = null;
      let nearestDistance = Infinity;
      for (const item of interactables) {
        const position = item.character ? characters[item.character].root.position : item.position;
        const dx = player.root.position.x - position.x;
        const dz = player.root.position.z - position.z;
        const distance = Math.hypot(dx, dz);
        if (distance < item.range && distance < nearestDistance) {
          nearest = { ...item, distance };
          nearestDistance = distance;
        }
      }
      return nearest;
    },
    interact() {
      return this.getNearest()?.id ?? null;
    },
    setQuestTarget(id) {
      activeMarkerId = id;
      markers.forEach((marker, key) => { marker.visible = key === id; });
    },
    setRenjiAtGate(value = true) {
      if (value) {
        characters.Renji.root.position.set(0, terrainHeight(0, 18.1), 18.1);
        characters.Renji.root.rotation.y = Math.PI;
      } else {
        characters.Renji.root.position.set(-8.8, terrainHeight(-8.8, 1.8), 1.8);
        characters.Renji.root.rotation.y = 0.8;
      }
    },
    setRenjiAtBridge(value = true) {
      if (value) {
        characters.Renji.root.position.set(0, terrainHeight(0, 45.3), 45.3);
        characters.Renji.root.rotation.y = Math.PI;
      } else {
        this.setRenjiAtGate(true);
      }
    },
    startSwordSwing() {
      swingRemaining = 0.42;
    },
    setBokken(value) {
      if (player.bokken) player.bokken.visible = value;
    },
    reset() {
      player.root.position.set(0, terrainHeight(0, 9), 9);
      player.root.rotation.set(0, 0, 0);
      cameraState.yaw = 0;
      cameraState.pitch = 0.29;
      characters.Renji.root.position.set(-8.8, terrainHeight(-8.8, 1.8), 1.8);
      characters.Renji.root.rotation.y = 0.8;
      if (player.bokken) player.bokken.visible = false;
      activeMarkerId = null;
      nearestId = null;
      markers.forEach((marker) => { marker.visible = false; });
      callbacks.onNearby?.(null);
    },
    setCameraYaw(value) {
      cameraState.yaw = value;
    },
    recenterCamera() {
      cameraState.yaw = player.root.rotation.y;
      cameraState.pitch = 0.29;
    },
    dispose() {
      resizeObserver.disconnect();
      pointer.removeEventListener('pointerdown', onPointerDown);
      pointer.removeEventListener('pointermove', onPointerMove);
      pointer.removeEventListener('pointerup', onPointerUp);
      pointer.removeEventListener('pointercancel', onPointerUp);
      pointer.removeEventListener('contextmenu', onContextMenu);
      if (scene.background?.isTexture) scene.background.dispose();
      if (scene.environment?.isTexture && scene.environment !== scene.background) scene.environment.dispose();
      panorama.dispose();
      scene.traverse((object) => {
        if (object.geometry) object.geometry.dispose();
        if (object.material) {
          const materials = Array.isArray(object.material) ? object.material : [object.material];
          materials.forEach((entry) => {
            if (entry.map) entry.map.dispose();
            entry.dispose();
          });
        }
      });
      renderer.dispose();
      renderer.domElement.remove();
    },
  };
  return world;
}
