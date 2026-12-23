// PLAZA (key: plaza) - the hub as a calm, open village green. Light stone walks join a round spawn plaza to the
// treadmills (under one long timber pergola), the shop (a small timber kiosk with a red roof), the mutation machine (on a
// round stone dais ringed by planters) and the canyon mouth (two stone pillars and a lintel sign). Lots of open grass.
// Built from blocks, cylinders, balls, cones, wedges and painted boards (Roblox Parts).
(function () {
  'use strict';
  const C = {
    pave: 0xcfc0a2, paveDk: 0xb19d7c, stone: 0xddd1bb, stoneDk: 0xbcac90, soil: 0x6b4f37,
    wood: 0xc98f55, woodLt: 0xdcae78, woodDk: 0x7d5030, white: 0xfaf7ee, red: 0xd9473c, redDk: 0xb63a31,
    leaf: 0x5aa54f, leaf2: 0x72b960, leaf3: 0x4a9246, iron: 0x4a433c, brass: 0xc9a25a, belt: 0x3c3d42,
    glow: 0xffefc4, glass: 0xd6eeff,
  };
  const INK = '#3b2a1d', SUB = '#6e5a44', BOARD = '#f7f0e1', RULE = '#c9ae84', ACCENT = '#d9473c';
  const hex = c => '#' + c.toString(16).padStart(6, '0');
  const S = []; // build steps, run in order

  function kit(ctx, H) {
    const T = H.THREE, K = { T, R: H.rng(2026) };
    K.g = (x, y, z, ry = 0, parent = ctx.group) => { const g = new T.Group(); g.position.set(x, y, z); g.rotation.y = ry; parent.add(g); return g; };
    // a round slab with the texture laid flat (one tile per `per` studs), so big stone discs do not stretch it
    K.disc = (r, h, p, color, o = {}) => {
      const m = H.cyl(ctx, r, h, p, color, Object.assign({ seg: 48 }, o));
      const per = o.per || 3, a = m.geometry.attributes, uv = a.uv;
      for (let i = 0; i < uv.count; i++) {
        const x = a.position.getX(i), y = a.position.getY(i), z = a.position.getZ(i);
        if (Math.abs(a.normal.getY(i)) > 0.5) uv.setXY(i, x / per, z / per); else uv.setXY(i, Math.atan2(z, x) * r / per, y / per);
      }
      uv.needsUpdate = true; return m;
    };
    // a painted patch lying on the ground, lit like the floor; `up` = where the top of the picture points
    K.decal = (w, d, x, y, z, paint, up = 'z', o = {}) => {
      const m = new T.Mesh(new T.PlaneGeometry(w, d), new T.MeshStandardMaterial({ map: H.canvasTex(w, d, paint), transparent: true, depthWrite: false, roughness: 0.85 }));
      m.rotation.set(-Math.PI / 2, 0, { z: Math.PI, '-z': 0, x: -Math.PI / 2, '-x': Math.PI / 2 }[up]);
      m.position.set(x, y, z); m.receiveShadow = true; m.renderOrder = 1; (o.parent || ctx.group).add(m); return m;
    };
    // clean sign paint: warm cream board, a fine rule, dark walnut letters, an optional short red dash under the title
    K.paint = (lines, o = {}) => (g, W, Hh) => {
      g.fillStyle = o.bg || BOARD; g.fillRect(0, 0, W, Hh);
      const m = Math.min(W, Hh) * 0.08;
      g.strokeStyle = o.rule || RULE; g.lineWidth = m * 0.3; H.rr(g, m, m, W - 2 * m, Hh - 2 * m, m * 0.9); g.stroke();
      if (o.dash) { g.fillStyle = ACCENT; H.rr(g, W * 0.44, Hh * o.dash, W * 0.12, Hh * 0.035, Hh * 0.017); g.fill(); }
      for (const L of lines) H.text(g, W, Hh, Object.assign({ color: INK }, L));
    };
    // a sign board in a timber frame; its front looks along local -z, turned by o.ry (Math.PI = toward the plots)
    K.board = (w, h, p, paint, o = {}) => {
      const g = K.g(p[0], p[1], p[2], o.ry || 0, o.parent);
      H.box(ctx, [w + 0.6, h + 0.6, 0.45], [0, 0, 0], o.frame || C.wood, { parent: g, map: 'wood', per: 3 });
      H.face(ctx, w, h, [0, 0, -0.235], paint, { parent: g });
      if (o.back !== false) H.face(ctx, w, h, [0, 0, 0.235], o.backPaint || paint, { parent: g, ry: 0 });
      return g;
    };
    // an upright triangle plate (a gable end): base w at p[1], apex h above it, d thick; faces +-z unless o.ry
    K.tri = (w, h, d, p, color, o = {}) => {
      const geo = new T.ExtrudeGeometry(new T.Shape([new T.Vector2(-w / 2, 0), new T.Vector2(w / 2, 0), new T.Vector2(0, h)]), { depth: d, bevelEnabled: false });
      geo.translate(0, 0, -d / 2);
      const m = new T.Mesh(geo, H.mat(color)); m.position.set(p[0], p[1], p[2]); m.rotation.y = o.ry || 0;
      m.castShadow = m.receiveShadow = true; (o.parent || ctx.group).add(m); return m;
    };
    // a cloth banner hung by its top edge at p, waving gently (more toward the hem)
    K.cloth = (w, h, p, paint, ph, o = {}) => {
      const m = H.face(ctx, w, h, [p[0], p[1] - h / 2, p[2]], paint, { ry: o.ry ?? 0, transparent: true, double: true, segX: 4, segY: 10 });
      H.waveVerts(ctx, m, (x, y, t) => (Math.sin(t * 1.5 + ph + y * 0.45) * 0.32 + Math.sin(t * 2.6 + ph + x * 0.8) * 0.06) * (h / 2 - y) / h);
      return m;
    };
    // a slow sway for trees and flowers (a group pivoting at its foot)
    K.sway = (g, ph, amp = 0.03, sp = 0.8) => ctx.anims.push(t => { g.rotation.z = Math.sin(t * sp + ph) * amp; g.rotation.x = Math.sin(t * sp * 0.73 + ph * 1.7) * amp * 0.6; });
    return K;
  }

  // ================================================================ 1. the round spawn plaza and the light stone walks (to the treadmills and shop, the machine and the canyon mouth)
  S.push((ctx, H, K) => {
    const { x, z } = H.LAYOUT.spawn, top = 0.25;
    // the plaza: light paving inside a darker kerb ring, a fine inlay of rings and rays, a softly glowing ring
    K.disc(13.0, 0.34, [x, 0.17, z], C.paveDk, { map: 'stone', per: 2.4 });
    K.disc(12.3, 0.4, [x, 0.2, z], C.pave, { map: 'stone', per: 3.2 });
    K.decal(24.6, 24.6, x, 0.41, z, (g, W) => {
      const c = W / 2, k = W / 24.6; // px per stud
      g.fillStyle = 'rgba(146,120,86,.45)';
      g.beginPath(); g.arc(c, c, 11.5 * k, 0, 7); g.arc(c, c, 11.15 * k, 0, 7, true); g.fill();
      g.beginPath(); g.arc(c, c, 9.65 * k, 0, 7); g.arc(c, c, 9.4 * k, 0, 7, true); g.fill();
      for (let i = 0; i < 24; i++) { // short rays between the rings, longer on the eight main points
        const r1 = 9.95 * k, r2 = (i % 3 ? 10.45 : 10.85) * k;
        g.save(); g.translate(c, c); g.rotate(i / 24 * Math.PI * 2); g.fillRect(r1, -0.07 * k, r2 - r1, 0.14 * k); g.restore();
      }
    });
    const halo = H.ring(ctx, 11.85, 0.08, [x, 0.42, z], 0xfff1c9, { kind: 'neon', unique: true });
    H.glowPulse(ctx, halo, 0, 0.55, 1.1);
    // the spawn pad keeps its 12 x 12 footprint: a stone block on a darker plinth, a simple round inlay on top
    H.box(ctx, [12.8, 0.3, 12.8], [x, 0.55, z], C.stoneDk, { map: 'stone', per: 2 });
    H.box(ctx, [12, 0.4, 12], [x, 0.9, z], C.stone, { map: 'stone', per: 3 });
    K.decal(11.2, 11.2, x, 1.11, z, (g, W) => {
      const c = W / 2, r = W * 0.4;
      const star = (R, w, rot, col) => {
        g.fillStyle = col; g.beginPath();
        for (let i = 0; i < 8; i++) { const a = i / 8 * Math.PI * 2 - Math.PI / 2 + rot, q = i % 2 ? w : R; g.lineTo(c + Math.cos(a) * q, c + Math.sin(a) * q); }
        g.closePath(); g.fill();
      };
      g.fillStyle = 'rgba(255,252,242,.7)'; g.beginPath(); g.arc(c, c, r, 0, 7); g.fill();
      g.strokeStyle = '#8fb27c'; g.lineWidth = W * 0.022; g.beginPath(); g.arc(c, c, r, 0, 7); g.stroke();
      g.lineWidth = W * 0.007; g.beginPath(); g.arc(c, c, r * 0.87, 0, 7); g.stroke();
      star(r * 0.5, r * 0.11, Math.PI / 4, '#a9c497');    // the small diagonal star
      star(r * 0.8, r * 0.15, 0, '#c4a476');              // the long star, its top point toward the path
      g.fillStyle = ACCENT; g.beginPath(); g.arc(c, c, r * 0.085, 0, 7); g.fill();
    }, '-z');
    // walks: light paving between darker kerbs (a touch higher); kerbs on the long sides ('z' = the walk runs along x)
    const walk = (x0, x1, z0, z1, kerbs = 'z') => {
      H.box(ctx, [x1 - x0, top, z1 - z0], [(x0 + x1) / 2, top / 2, (z0 + z1) / 2], C.pave, { map: 'stone', per: 3, shadow: false });
      if (kerbs === 'z') for (const zz of [z0, z1]) H.box(ctx, [x1 - x0 + 0.45, 0.32, 0.45], [(x0 + x1) / 2, 0.16, zz], C.paveDk, { shadow: false });
      if (kerbs === 'x') for (const xx of [x0, x1]) H.box(ctx, [0.45, 0.32, z1 - z0], [xx, 0.16, (z0 + z1) / 2], C.paveDk, { shadow: false });
    };
    walk(-50, 73, -38.6, -34.4);          // the promenade along the treadmills to the shop
    walk(-71, 33.8, -66.2, -61.8);        // the cross walk: the machine, the plaza and the path gate
    walk(-4, 4, -71, -66.2, 'x');         // a short step into the canyon mouth
    walk(-71, -49, -61.8, -59.8, '');     // the machine apron up to the dais
    walk(53, 71, -34.4, -27.6, '');       // the shop forecourt
    H.box(ctx, [0.45, 0.32, 4.2], [-50, 0.16, -36.5], C.paveDk, { shadow: false });   // end kerbs
    H.box(ctx, [0.45, 0.32, 4.4], [-71, 0.16, -64], C.paveDk, { shadow: false });
  });

  // ================================================================ 2. one long timber pergola over the treadmill row (posts only in the gaps between treadmills)
  S.push((ctx, H, K) => {
    const zf = -33.5, zb = -14.5, xs = [-48, -16, 16, 48], top = 10.5, W = { map: 'wood', per: 3 };
    for (const x of xs) for (const z of [zf, zb]) {
      H.box(ctx, [1.8, 0.9, 1.8], [x, 0.45, z], C.stoneDk, { map: 'stone', per: 2 });     // stone footing
      H.box(ctx, [1.0, top - 0.9, 1.0], [x, 0.9 + (top - 0.9) / 2, z], C.wood, W);       // post
      // knee braces along the beam (both ways on the inner posts, inward on the end posts)
      for (const s of [-1, 1]) if (Math.abs(x + s * 3) < 50) H.beam(ctx, [x, top - 2.6, z], [x + s * 2.8, top + 0.1, z], 0.42, C.wood);
    }
    for (const z of [zf, zb]) H.box(ctx, [98.4, 1.3, 0.9], [0, top + 0.65, z], C.wood, W);  // the two main beams
    for (let x = -48; x <= 48; x += 8) H.box(ctx, [0.6, 1.0, 24], [x, top + 1.8, (zf + zb) / 2], C.woodLt, W); // rafters, overhanging both beams
    for (let k = 0; k < 6; k++) H.box(ctx, [97.6, 0.35, 0.5], [0, top + 2.47, zf - 1.2 + k * (zb - zf + 2.4) / 5], C.wood, W); // top slats
    // one clean board on the front beam, over the middle of the row
    K.board(13, 1.9, [0, top + 0.65, zf - 0.68], K.paint([{ t: 'TREADMILLS', size: 0.62, y: 0.54 }]), { back: false });
  });

  // ================================================================ 3. the six treadmills in clean timber frames (positions and use unchanged; console over the -z end)
  S.push((ctx, H, K) => {
    const W = { map: 'wood', per: 3.5 }, tilt = -8 * H.D2R;
    H.LAYOUT.treadmills.forEach((t, i) => {
      const x = t.x, z = t.z, cz = z - 5.6, label = t.name + '  +' + t.speed + ' Speed/s';
      H.box(ctx, [8, 0.8, 14], [x, 0.4, z], C.wood, W);                                   // timber base
      for (const s of [-1, 1]) H.box(ctx, [0.9, 0.5, 14.2], [x + s * 3.55, 1.05, z], C.woodLt, W); // side rails
      H.box(ctx, [6.1, 0.35, 12], [x, 1.175, z], C.belt);                                  // belt, top at 1.35
      const slats = [];                                                                    // belt slats roll toward the plots, slowly
      for (let k = 0; k < 4; k++) slats.push(H.box(ctx, [5.8, 0.03, 0.4], [x, 1.37, z], 0x56585f, { shadow: false }));
      const sp = 1.1 + i * 0.3;
      ctx.anims.push(tt => slats.forEach((m, k) => { m.position.z = z - 5.8 + ((k * 3 + tt * sp) % 12) * 0.97; }));
      H.box(ctx, [7.8, 1.4, 1.8], [x, 1.5, z - 6.9], C.woodLt, W);                         // motor hood
      // the console: two posts, a cream board with a timber cap, the label toward the runner (+z) and toward the spawn (-z)
      for (const s of [-1, 1]) H.box(ctx, [0.5, 4.6, 0.5], [x + s * 3.55, 3.1, cz], C.wood, W);
      const con = H.box(ctx, [7.6, 1.8, 0.5], [x, 5.3, cz], C.wood, W); con.rotation.x = tilt;
      H.box(ctx, [8.2, 0.28, 1.0], [x, 6.36, cz - 0.08], C.woodDk);
      const paint = (g, Wd, Hh) => {
        g.fillStyle = BOARD; g.fillRect(0, 0, Wd, Hh);
        g.fillStyle = hex(t.color); g.fillRect(0, Hh * 0.86, Wd, Hh * 0.14);
        g.beginPath(); g.arc(Wd * 0.06, Hh * 0.45, Hh * 0.17, 0, 7); g.fill();
        H.text(g, Wd, Hh, { t: label, size: 0.46, y: 0.44, x: 0.53, font: 'body', color: INK, maxW: 0.84 });
      };
      for (const s of [1, -1]) { // s = 1: the front, toward the runner
        const f = H.face(ctx, 7.2, 1.45, [x, 5.3 - s * Math.sin(tilt) * 0.26, cz + s * Math.cos(tilt) * 0.26], paint, { ry: s > 0 ? 0 : Math.PI });
        f.rotation.x = tilt;
      }
      // hand rails along the sides, out of the belt zone
      for (const s of [-1, 1]) {
        H.beam(ctx, [x + s * 3.62, 4.3, cz + 0.2], [x + s * 3.62, 3.7, z - 1.6], 0.28, C.woodDk, { round: true });
        H.box(ctx, [0.28, 2.4, 0.28], [x + s * 3.62, 2.5, z - 1.6], C.woodDk);
      }
    });
  });

  // ================================================================ 4. the shop: a small timber kiosk with a pitched red roof, a clean board on the ridge and a turning weathervane
  S.push((ctx, H, K) => {
    const { x, z } = H.LAYOUT.shop, zf = -27.2, zb = -14.8, zm = (zf + zb) / 2, W = { map: 'wood', per: 3.5 };
    const a = Math.atan2(3.8, 6.2), ry = 12.6, t = 0.45; // roof pitch, ridge height, roof thickness
    H.box(ctx, [18.8, 0.4, 13.6], [x, 0.2, zm], C.wood, { map: 'wood', per: 2.5 });             // deck
    H.box(ctx, [14, 3.4, 5], [x, 2.1, z], C.white, W);                                          // counter (same 14 x 5), white boards
    H.box(ctx, [14.6, 0.3, 5.6], [x, 3.95, z], C.wood, W);
    for (const sx of [-1, 1]) for (const pz of [zf, zb]) H.box(ctx, [0.8, 8.4, 0.8], [x + sx * 8.7, 4.6, pz], C.wood, W); // posts
    H.box(ctx, [17.4, 8.4, 0.4], [x, 4.6, zb], C.white, W);                                     // back wall
    H.box(ctx, [0.4, 8.4, 12.4], [x - 8.7, 4.6, zm], C.white, W);                               // closed side toward the treadmills
    H.box(ctx, [0.4, 3.4, 12.4], [x + 8.7, 2.1, zm], C.white, W);                               // half wall on the far side
    H.box(ctx, [0.7, 0.25, 12.8], [x + 8.7, 3.92, zm], C.wood);
    H.box(ctx, [18.2, 0.6, 0.7], [x, 8.5, zf], C.wood, W);                                      // front header
    for (const sx of [-1, 1]) H.box(ctx, [0.7, 0.6, 12.4], [x + sx * 8.7, 8.5, zm], C.wood, W);
    // the roof: two red tiled planes, a darker ridge, white barge boards and white gable ends
    for (const s of [-1, 1]) { // s = -1: the front plane, toward the canyon (a shorter eave, kept out of the counter-front zone)
      const run = s < 0 ? 6.9 : 7.6, L = run / Math.cos(a), cy = ry - (run / 2) * Math.tan(a) - (t / 2) * Math.cos(a);
      const cz = zm + s * (run / 2 - (t / 2) * Math.sin(a)), rot = [s * a / H.D2R, 0, 0];
      H.box(ctx, [20.2, t, L], [x, cy, cz], C.red, { map: 'tiles', per: 1.3, rot });
      for (const sx of [-1, 1]) H.box(ctx, [0.25, 0.6, L], [x + sx * 10.2, cy - 0.12, cz], C.white, { rot });
    }
    H.box(ctx, [20.5, 0.42, 0.9], [x, ry + 0.05, zm], C.redDk);
    for (const sx of [-1, 1]) K.tri(12.4, 3.8, 0.3, [x + sx * 8.7, 8.55, zm], C.white, { ry: Math.PI / 2 });
    // signs: a two-sided board standing on the ridge, and a long board on the side wall toward the treadmills and spawn
    const shopPaint = K.paint([{ t: 'SHOP', size: 0.5, y: 0.38 }, { t: 'PLOTS & TREADMILLS', size: 0.19, y: 0.79, font: 'body', color: SUB }], { dash: 0.6 });
    for (const sx of [-1, 1]) H.box(ctx, [0.5, 1.4, 0.5], [x + sx * 4, ry + 0.5, zm], C.woodDk);
    K.board(12, 3.6, [x, ry + 2.9, zm], shopPaint);
    K.board(9.6, 2.7, [x - 8.7 - 0.45, 5.9, zm], shopPaint, { ry: Math.PI / 2, back: false });
    // the weathervane on the ridge's near end: an iron arrow that swings with the breeze
    const wv = K.g(x - 8.4, ry + 0.25, zm);
    H.cyl(ctx, 0.09, 3.4, [0, 1.7, 0], C.iron, { parent: wv, seg: 8 });
    H.ball(ctx, 0.3, [0, 1.2, 0], C.brass, { parent: wv, seg: 10 });
    for (const r of [0, 90]) H.box(ctx, [1.9, 0.08, 0.08], [0, 2.2, 0], C.iron, { parent: wv, rot: [0, r, 0] });
    const arrow = K.g(0, 3.05, 0, 0, wv);
    H.box(ctx, [2.8, 0.12, 0.12], [0, 0, 0], C.iron, { parent: arrow });
    H.cone(ctx, 0.25, 0.6, [1.6, 0, 0], C.iron, { parent: arrow, rot: [0, 0, -90], seg: 8 });
    H.box(ctx, [0.9, 0.7, 0.06], [-1.2, 0.12, 0], C.iron, { parent: arrow });
    ctx.anims.push(tt => { arrow.rotation.y = 0.9 * Math.sin(tt * 0.27) + 0.35 * Math.sin(tt * 0.71 + 1); });
    // inside: one shelf of potted plants; outside: two big pots with round shrubs at the forecourt corners
    H.box(ctx, [15, 0.25, 1.3], [x, 6.3, zb - 0.85], C.wood);
    for (const dx of [-4.5, 0, 4.5]) {
      H.cyl(ctx, 0.45, 0.8, [x + dx, 6.83, zb - 0.85], 0xc27a4e, { r2: 0.55, seg: 12 });
      H.ball(ctx, 0.62, [x + dx, 7.62, zb - 0.85], C.leaf2, { seg: 10 });
    }
    [[x - 11.8, 0], [x + 11.8, 2]].forEach(([px, ph]) => { // just outside the counter-front zone
      H.cyl(ctx, 1.1, 1.6, [px, 0.8, -29.8], 0xc27a4e, { r2: 1.35, seg: 16 });
      const g = K.g(px, 1.6, -29.8);
      H.ball(ctx, 1.55, [0, 1.1, 0], C.leaf, { parent: g, seg: 14 });
      K.sway(g, ph, 0.03, 0.9);
    });
  });

  // ================================================================ 5. the mutation machine on a round stone dais, a low ring of planters round it; its core and rings are the one bright thing
  S.push((ctx, H, K) => {
    const { x, z } = H.LAYOUT.machine, T = K.T;
    // the dais: low enough (0.5) to step onto anywhere, so it may run under the panel front
    K.disc(12.0, 0.4, [x, 0.2, z], C.paveDk, { map: 'stone', per: 2.4 });
    K.disc(11.4, 0.5, [x, 0.25, z], C.pave, { map: 'stone', per: 3.2 });
    // seven stone planters on the north and side arcs (the south is open for the panel), flowers nodding on top
    const FL = [0xffffff, 0xffc7d6, 0xffe08a];
    [-15, 20, 55, 90, 125, 160, 195].forEach((deg, i) => {
      const a = deg * H.D2R, px = x + Math.cos(a) * 10.2, pz = z + Math.sin(a) * 10.2, rot = [0, 90 - deg, 0];
      H.box(ctx, [4.4, 1.1, 1.5], [px, 1.05, pz], C.stone, { map: 'stone', per: 2, rot });
      H.box(ctx, [4.0, 0.5, 1.15], [px, 1.75, pz], i % 2 ? C.leaf : C.leaf3, { rot });
      const g = K.g(px, 1.95, pz, (90 - deg) * H.D2R);
      for (let k = 0; k < 3; k++) H.ball(ctx, 0.38, [(k - 1) * 1.25, 0.3 + (k % 2) * 0.15, 0], FL[(i + k) % 3], { parent: g, seg: 8 });
      K.sway(g, i * 1.3, 0.05, 1.1);
    });
    // the machine (base radius 8): a stepped stone plinth, a glass case and dome on white ribs, a stone crown with a brass finial
    K.disc(8.0, 1.4, [x, 1.2, z], C.stoneDk, { map: 'stone', per: 2 });
    K.disc(7.1, 1.0, [x, 2.4, z], C.stone, { map: 'stone', per: 2 });
    H.ring(ctx, 5.75, 0.22, [x, 2.95, z], C.brass, { kind: 'metal' });
    const glass = H.mat(C.glass, { kind: 'glass', opacity: 0.22, side: true });
    const tube = new T.Mesh(new T.CylinderGeometry(5.6, 5.6, 5.4, 40, 1, true), glass); tube.position.set(x, 5.6, z); ctx.group.add(tube);
    const dome = new T.Mesh(new T.SphereGeometry(5.6, 40, 14, 0, Math.PI * 2, 0, Math.PI / 2), glass); dome.position.set(x, 8.3, z); ctx.group.add(dome);
    H.ring(ctx, 5.66, 0.2, [x, 8.3, z], C.white);
    for (let k = 0; k < 4; k++) { const a = (k + 0.5) * Math.PI / 2; H.box(ctx, [0.3, 5.4, 0.3], [x + Math.cos(a) * 5.66, 5.6, z + Math.sin(a) * 5.66], C.white, { rot: [0, -a / H.D2R, 0] }); }
    for (let k = 0; k < 2; k++) { const r = new T.Mesh(new T.TorusGeometry(5.66, 0.14, 6, 30, Math.PI), H.mat(C.white)); r.position.set(x, 8.3, z); r.rotation.y = Math.PI / 4 + k * Math.PI / 2; r.castShadow = true; ctx.group.add(r); }
    H.cyl(ctx, 1.7, 0.6, [x, 14.1, z], C.stone, { r2: 1.3 });
    H.ball(ctx, 0.5, [x, 14.85, z], C.brass, { kind: 'metal', seg: 12 });
    // the core on a brass stem: it breathes slowly, its aura swells, two rings turn round it
    H.cyl(ctx, 1.25, 0.6, [x, 3.2, z], C.brass, { kind: 'metal', r2: 0.6 });
    H.cyl(ctx, 0.35, 2.6, [x, 4.8, z], C.brass, { kind: 'metal' });
    const core = H.ball(ctx, 1.75, [x, 7.6, z], 0xc77dff, { kind: 'neon', unique: true, seg: 24 });
    const aura = H.ball(ctx, 2.5, [x, 7.6, z], 0xd9a6ff, { kind: 'neon', opacity: 0.2, unique: true, seg: 24 });
    const r1 = H.ring(ctx, 3.8, 0.2, [x, 7.6, z], 0xffd27a, { kind: 'neon' }), r2 = H.ring(ctx, 3.25, 0.17, [x, 7.6, z], 0x9fe8ff, { kind: 'neon' });
    const base = core.material.color.clone();
    ctx.anims.push(t => {
      core.material.color.copy(base).multiplyScalar(0.82 + 0.18 * Math.sin(t * 1.4));
      aura.scale.setScalar(1 + 0.1 * Math.sin(t * 1.4));
      r1.rotation.set(Math.sin(t * 0.6) * 0.3, t * 0.8, 0); r2.rotation.set(Math.PI / 2, 0, t * 0.65);
    });
  });

  // ================================================================ 6. the machine's panel (the same 16 x 3 x 4 block, used from -z) and its sign on two timber posts, turned toward the spawn
  S.push((ctx, H, K) => {
    const { x, z } = H.LAYOUT.machine, pz = -58, W = { map: 'wood', per: 2 };
    H.box(ctx, [14.4, 2.5, 3.2], [x, 1.75, pz + 0.2], C.stoneDk, { map: 'stone', per: 2 });    // stone pedestal
    H.box(ctx, [16, 3, 4], [x, 4.5, pz], C.wood, W);                                            // the panel block
    H.box(ctx, [16.4, 0.3, 4.4], [x, 6.15, pz], C.woodDk);
    H.face(ctx, 15.2, 2.3, [x, 4.5, pz - 2.02], K.paint([{ t: 'SPIN TO MUTATE', size: 0.44, y: 0.44 }], { dash: 0.76 }));
    const btn = H.cyl(ctx, 0.95, 0.4, [x, 6.5, pz - 0.5], C.red, { kind: 'neon', unique: true });   // the one red button, glowing softly
    H.cyl(ctx, 1.25, 0.2, [x, 6.35, pz - 0.5], C.iron);
    H.glowPulse(ctx, btn, 0, 0.6, 1.5);
    for (const s of [-1, 1]) H.cyl(ctx, 0.35, 0.3, [x + s * 4, 6.45, pz - 0.9], C.brass, { kind: 'metal', seg: 12 });
    // the sign: a board between two tall posts with a lintel, behind the machine and turned to face the spawn and the walk
    const sg = K.g(x - 9.2, 0, z + 9.2, -Math.PI / 4);
    for (const s of [-1, 1]) {
      H.box(ctx, [1.9, 0.9, 1.9], [s * 10.8, 0.45, 0], C.stoneDk, { map: 'stone', per: 2, parent: sg });
      H.box(ctx, [0.9, 21.6, 0.9], [s * 10.8, 11.7, 0], C.wood, { map: 'wood', per: 3, parent: sg });
    }
    H.box(ctx, [23.6, 0.7, 1.1], [0, 22.85, 0], C.wood, { map: 'wood', per: 3, parent: sg });
    K.board(20, 5.6, [0, 18.6, 0], K.paint([{ t: 'MUTATION MACHINE', size: 0.36, y: 0.38, maxW: 0.86 }, { t: 'SPIN TO MUTATE', size: 0.2, y: 0.78, font: 'body', color: SUB }], { dash: 0.6 }), { parent: sg });
  });

  // ================================================================ 7. the path gate: two stone pillars and a low timber lintel over the cross walk, the sign standing on it, two cloth banners
  S.push((ctx, H, K) => {
    // pillar centres: shafts just outside the spawn-to-path zone; the lintel sits just above that zone (y 14) and low
    // enough that the treadmills view (camera at -34, 20, -64) looks over it
    const gz = -64, px = 31.4, ly = 15.7;
    for (const s of [-1, 1]) {
      const x = s * px;
      H.box(ctx, [4.4, 1.1, 4.4], [x, 0.55, gz], C.stoneDk, { map: 'stone', per: 2 });   // plinth (lower than the zone floor, 1.2)
      H.box(ctx, [2.6, 12.95, 2.6], [x, 7.575, gz], C.stone, { map: 'stone', per: 2.4 }); // shaft
      H.box(ctx, [3.8, 0.9, 3.8], [x, 14.5, gz], C.stoneDk, { map: 'stone', per: 2 });   // capital, above the zone
      // a lantern standing on the lintel over each pillar, glowing softly
      H.box(ctx, [1.5, 0.3, 1.5], [x, 16.9, gz], C.iron);
      const lamp = H.box(ctx, [1.0, 1.3, 1.0], [x, 17.7, gz], C.glow, { kind: 'neon', unique: true });
      H.glowPulse(ctx, lamp, s, 0.75, 1.2);
      H.cone(ctx, 1.05, 0.8, [x, 18.75, gz], C.iron, { seg: 4, rot: [0, 45, 0] });
      H.ball(ctx, 0.2, [x, 19.25, gz], C.brass, { seg: 8 });
    }
    H.box(ctx, [67.4, 1.4, 1.8], [0, ly, gz], C.wood, { map: 'wood', per: 3 });        // lintel
    H.box(ctx, [68.2, 0.35, 2.3], [0, ly + 0.87, gz], C.woodDk);                         // its cap board
    // the sign standing on the lintel: THE PATH toward the hub, a welcome back toward the canyon
    const peaks = (g, W, Hh, ex) => { // a small pair of hills either side of the text
      for (const [dx, h, c] of [[-0.03, 0.42, '#9cc08a'], [0.03, 0.55, '#7aa86a']]) {
        const cx = W * (ex + dx), b = Hh * 0.74, w = Hh * 0.36;
        g.fillStyle = c; g.beginPath(); g.moveTo(cx - w, b); g.lineTo(cx, b - Hh * h); g.lineTo(cx + w, b); g.closePath(); g.fill();
      }
    };
    const front = (g, W, Hh) => {
      K.paint([{ t: 'THE PATH', size: 0.33, y: 0.28 }, { t: '⬆ LEVELS 1–5', size: 0.17, y: 0.6, color: '#4f7f40' },
        { t: 'WALK UP, ROLL DOWN', size: 0.13, y: 0.8, font: 'body', color: SUB }], { dash: 0.46 })(g, W, Hh);
      peaks(g, W, Hh, 0.1); peaks(g, W, Hh, 0.9);
    };
    const back = K.paint([{ t: 'WELCOME BACK', size: 0.3, y: 0.36 }, { t: 'SHOP  ·  TREADMILLS  ·  MUTATION MACHINE', size: 0.13, y: 0.72, font: 'body', color: SUB }], { dash: 0.55 });
    K.board(28, 6.4, [0, ly + 1.05 + 3.5, gz], front, { ry: Math.PI, backPaint: back });
    // two tall cloth banners hang down the pillars' faces toward the hub (outside the walk zone, clear of the stone)
    const banner = (g, W, Hh) => {
      g.fillStyle = '#86b274'; g.beginPath(); g.moveTo(0, 0); g.lineTo(W, 0); g.lineTo(W, Hh); g.lineTo(W / 2, Hh * 0.9); g.lineTo(0, Hh); g.closePath(); g.fill();
      g.strokeStyle = '#f7f0e1'; g.lineWidth = W * 0.05; g.beginPath(); g.moveTo(W * 0.1, Hh * 0.05); g.lineTo(W * 0.1, Hh * 0.88); g.moveTo(W * 0.9, Hh * 0.05); g.lineTo(W * 0.9, Hh * 0.88); g.stroke();
      const cx = W / 2, cy = Hh * 0.42, r = W * 0.26; // a simple leaf
      g.fillStyle = '#f7f0e1'; g.beginPath(); g.moveTo(cx, cy - r * 1.5); g.quadraticCurveTo(cx + r * 1.1, cy, cx, cy + r * 1.5); g.quadraticCurveTo(cx - r * 1.1, cy, cx, cy - r * 1.5); g.fill();
      g.strokeStyle = '#86b274'; g.lineWidth = W * 0.025; g.beginPath(); g.moveTo(cx, cy - r * 1.2); g.lineTo(cx, cy + r * 1.7); g.stroke();
    };
    for (const s of [-1, 1]) {
      H.box(ctx, [2.8, 0.18, 0.18], [s * px, 13.9, gz + 1.65], C.iron);
      K.cloth(2.3, 7.3, [s * px, 13.85, gz + 1.75], banner, s * 1.7);
    }
  });

  // ================================================================ 8. a few trees in stone planters toward the side walls, lamp posts and benches by the promenade, petals drifting
  S.push((ctx, H, K) => {
    const tree = (x, z, s, ph) => {
      H.box(ctx, [4.4, 1.35, 4.4], [x, 0.675, z], C.stone, { map: 'stone', per: 2 });
      H.box(ctx, [4.8, 0.3, 4.8], [x, 1.5, z], C.stoneDk);                                     // coping
      H.box(ctx, [3.9, 0.14, 3.9], [x, 1.69, z], C.soil);
      const g = K.g(x, 1.6, z);                                                                 // the tree sways from its foot
      H.cyl(ctx, 0.42 * s, 5.6 * s, [0, 2.8 * s, 0], C.woodDk, { parent: g, r2: 0.28 * s, seg: 10 });
      H.ball(ctx, 3.0 * s, [0, 6.7 * s, 0], C.leaf, { parent: g, seg: 14 });
      H.ball(ctx, 2.3 * s, [1.6 * s, 5.7 * s, 0.6 * s], C.leaf2, { parent: g, seg: 12 });
      H.ball(ctx, 2.1 * s, [-1.4 * s, 6.0 * s, -0.9 * s], C.leaf3, { parent: g, seg: 12 });
      K.sway(g, ph, 0.022, 0.6);
    };
    // two loose groups on the open grass toward the side walls (canopies stay out of the plot-front lane)
    [[-92, -46, 1.1], [-106, -26, 1.0], [-124, -44, 1.2], [-64, -20, 1.05], [92, -48, 1.0], [106, -27, 1.15], [124, -45, 1.05], [84, -20, 1.1]].forEach(([x, z, s], i) => tree(x, z, s, i * 1.9));
    // lamp posts: a stone foot, a slim dark post, a warm frosted globe that glows softly
    const lamp = (x, z, ph) => {
      H.cyl(ctx, 0.75, 0.5, [x, 0.25, z], C.stoneDk, { seg: 12 });
      H.cyl(ctx, 0.2, 7.2, [x, 4.1, z], C.iron, { r2: 0.14, seg: 10 });
      H.cyl(ctx, 0.45, 0.25, [x, 7.8, z], C.iron, { seg: 12 });
      const glow = H.ball(ctx, 0.72, [x, 8.55, z], C.glow, { kind: 'neon', unique: true, seg: 14 });
      H.cone(ctx, 0.6, 0.45, [x, 9.45, z], C.iron, { seg: 12 });
      H.glowPulse(ctx, glow, ph, 0.78, 1.2);
    };
    [[-34, -40.6], [-12, -40.6], [12, -40.6], [34, -40.6]].forEach(([x, z], i) => lamp(x, z, i * 1.3));
    // benches: stone legs, a timber seat and back; `ry` turns where the sitter looks (0 = toward -z)
    const bench = (x, z, ry) => {
      const g = K.g(x, 0, z, ry);
      for (const s of [-1, 1]) H.box(ctx, [0.55, 1.0, 1.4], [s * 1.75, 0.5, 0], C.stoneDk, { parent: g });
      H.box(ctx, [4.6, 0.3, 1.6], [0, 1.15, 0], C.wood, { map: 'wood', per: 2, parent: g });
      H.box(ctx, [4.6, 1.0, 0.25], [0, 1.8, 0.7], C.wood, { map: 'wood', per: 2, parent: g });
    };
    bench(-23, -41.4, Math.PI); bench(23, -41.4, Math.PI);               // by the promenade, looking at the treadmills
    bench(-99, -36, -Math.PI / 2); bench(99, -38, Math.PI / 2);             // under the side trees, looking into the hub
    H.fallers(ctx, 16, [0xffffff, 0xffe1ea, 0xfff2c4], [-128, 128, -62, -14, 1, 26]);
  });

  // ================================================================ 9. vines on the four back pergola posts (out of the spawn and path views): a climbing stem, leaves over the slats, white blossoms nodding
  S.push((ctx, H, K) => {
    const zb = -14.5, top = 10.5;
    [[-48, zb, -1], [-16, zb, -1], [16, zb, -1], [48, zb, -1]].forEach(([x, z, f], i) => { // f = -1: a back post (its outer face looks to +z)
      const fz = z - f * 0.6, out = x > 0 ? 1 : -1; // the stem's face and the side away from the row's middle
      H.box(ctx, [0.3, top - 1.2, 0.2], [x, 0.9 + (top - 1.2) / 2, fz], C.leaf3, { shadow: false });
      H.ball(ctx, 0.75, [x + 0.3, 3.6, fz - f * 0.2], C.leaf2, { seg: 10 });
      H.ball(ctx, 0.7, [x - 0.3, 6.8, fz - f * 0.2], C.leaf, { seg: 10 });
      const c1 = H.ball(ctx, 2.4, [x, 13.15, z + f * 1.4], C.leaf, { seg: 14 }); c1.scale.y = 0.62;
      const c2 = H.ball(ctx, 1.7, [x + out * 2.2, 13.1, z + f * 2.6], C.leaf2, { seg: 12 }); c2.scale.y = 0.62;
      const g = K.g(x + out * 4, top, z);                                  // blossoms, past the knee brace
      [[-0.45, -0.75, 0], [0.35, -0.95, 0.2], [0, -0.65, -0.3]].forEach(([dx, dy, dz], k) =>
        H.cone(ctx, 0.32, 1.3, [dx, dy, dz], k % 2 ? 0xf6efe4 : 0xffffff, { parent: g, rot: [180, 0, 0], seg: 8 }));
      K.sway(g, i * 1.7, 0.08, 1.0);
    });
  });

  // ---- end of sections

  window.HUB_LOOKS.plaza = {
    name: 'Plaza',
    tag: 'calm, open and natural',
    notes: [
      ['Hub', 'A calm village green with lots of open grass. Light stone walks join a round stone spawn plaza to the treadmills (in timber frames under one long pergola), the shop (a small timber kiosk with a red roof), the mutation machine (on a stone dais ringed by planters) and the canyon mouth (two stone pillars and a lintel). A few trees in planters, lamp posts and benches.'],
      ['Signs', 'Clean cream boards with walnut letters in natural timber frames: SHOP on the kiosk’s ridge and side wall, MUTATION MACHINE on two posts turned toward the spawn, THE PATH standing on the gate, and every treadmill console labelled on both sides.'],
      ['Moving', 'Calm and natural: trees, shrubs and planter flowers sway, two cloth banners wave, lamps and lanterns glow softly, the weathervane swings, blossoms nod, a few petals drift, the belts roll, and the machine’s core breathes while its rings turn (the one bright thing).'],
      ['Build', 'All blocks, cylinders, balls, cones and Neon; sign text is SurfaceGui; petals become particles in the game. About 470 parts.'],
    ],
    build(ctx, H) {
      const K = kit(ctx, H);
      S.forEach((step, i) => { try { step(ctx, H, K); } catch (e) { console.error('plaza step ' + i + ' failed: ' + (e && e.stack || e)); } });
    },
  };
})();
