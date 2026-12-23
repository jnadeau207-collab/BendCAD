const TURBO = `vec3 turbo(float x){vec4 v=vec4(1.,x,x*x,x*x*x);vec2 w=v.zw*v.z;return clamp(vec3(dot(v,vec4(.13572138,4.61539260,-42.66032258,132.13108234))+dot(w,vec2(-152.94239396,59.28637943)),dot(v,vec4(.09140261,2.19418839,4.84296658,-14.18503333))+dot(w,vec2(4.27729857,2.82956604)),dot(v,vec4(.10667330,12.64194608,-60.58204836,110.36276771))+dot(w,vec2(-89.90310912,27.34824973))),0.,1.);}`;
export const turbo = x => {
  const c = (a, b) => { const p = [1, x, x * x, x ** 3, x ** 4, x ** 5]; return Math.round(255 * Math.min(1, Math.max(0, p.reduce((s, q, i) => s + q * [...a, ...b][i], 0)))); };
  return `rgb(${c([0.13572138, 4.6153926, -42.66032258, 132.13108234], [-152.94239396, 59.28637943])},${c([0.09140261, 2.19418839, 4.84296658, -14.18503333], [4.27729857, 2.82956604])},${c([0.1066733, 12.64194608, -60.58204836, 110.36276771], [-89.90310912, 27.34824973])})`;
};
const SCALE = Array.from({ length: 21 }, (_, i) => 0.03 + 0.94 * i / 20);
export const bar = `linear-gradient(to top, ${SCALE.map(turbo).join(',')})`;

export function readField(out) {
  const head = out.match(/^field nodes=(\d+) faces=(\d+) shapes=(\d+) stress=(\S+)$/m);
  if (!head) return null;
  const n = +head[1], shapes = +head[3], pos = new Float32Array(3 * n), us = Array.from({ length: shapes }, () => new Float32Array(3 * n)), vm = head[4] === 'none' ? null : new Float32Array(n), near = new Uint8Array(n), at = new Map(), idx = [];
  let i = 0;
  for (const l of out.slice(head.index).split('\n')) {
    if (l.startsWith('n ')) {
      const v = l.split(' ');
      at.set(v[1], i);
      for (let k = 0; k < 3; k++) { pos[3 * i + k] = +v[2 + k]; for (let s = 0; s < shapes; s++) us[s][3 * i + k] = +v[5 + 3 * s + k]; }
      if (vm) { vm[i] = +v[5 + 3 * shapes]; near[i] = v[6 + 3 * shapes] === 'clamp' ? 1 : 0; }
      i++;
    } else if (l.startsWith('t ')) {
      const [a, b, c, d, e, f] = l.split(' ').slice(1).map(x => at.get(x));
      idx.push(a, d, f, d, b, e, f, e, c, d, e, f);
    }
  }
  return i === n && idx.length === 12 * head[2] && idx.every(x => x !== undefined) ? { pos, us, vm, near, idx: new Uint32Array(idx) } : null;
}

export function plot(c, part, F) {
  const { THREE, scene, cv } = c, n = F.pos.length / 3, g = new THREE.BufferGeometry(), P = { shape: 0, by: F.vm ? 'stress' : 'move', gain: 0, play: false };
  g.setAttribute('position', new THREE.BufferAttribute(F.pos.slice(), 3));
  g.setAttribute('val', new THREE.BufferAttribute(new Float32Array(n), 1));
  g.setIndex(new THREE.BufferAttribute(F.idx, 1));
  const mat = new THREE.ShaderMaterial({ side: THREE.DoubleSide, uniforms: { hi: { value: 1 } },
    vertexShader: 'attribute float val;varying float v;varying vec3 q;void main(){v=val;vec4 m=modelViewMatrix*vec4(position,1.);q=m.xyz;gl_Position=projectionMatrix*m;}',
    fragmentShader: `uniform float hi;varying float v;varying vec3 q;${TURBO}void main(){vec3 n=normalize(cross(dFdx(q),dFdy(q)));float d=abs(n.z);vec3 c=turbo(.03+.94*clamp(v/hi,0.,1.))*(.72+.28*d);gl_FragColor=vec4(pow(c,vec3(2.2)),1.);}` });
  const mesh = new THREE.Mesh(g, mat), ray = new THREE.Raycaster();
  mesh.userData.unlit = true; mesh.frustumCulled = false; scene.add(mesh);
  const size = Math.hypot(...[0, 1, 2].map(k => part.info.hi[k] - part.info.lo[k]));
  const mags = () => { const u = F.us[P.shape], a = new Float32Array(n); for (let i = 0; i < n; i++) a[i] = Math.hypot(u[3 * i], u[3 * i + 1], u[3 * i + 2]); return a; };
  let mag = mags(), raf = 0;
  const held = Array.from({ length: n }, (_, i) => F.us.every(u => !u[3 * i] && !u[3 * i + 1] && !u[3 * i + 2]));
  P.clamped = held.some(Boolean) && !held.every(Boolean);
  const top = () => { const s = P.by === 'stress', v = s ? F.vm : mag; let k = -1; for (let i = 0; i < n; i++) if (!(s && P.clamped && (held[i] || F.near[i])) && (k < 0 || v[i] > v[k])) k = i; return k; };
  const place = w => { const u = F.us[P.shape], a = g.attributes.position, s = P.gain * w; for (let i = 0; i < 3 * n; i++) a.array[i] = F.pos[i] + s * u[i]; a.needsUpdate = true; g.boundingSphere = null; c.dirty(); };
  const where = i => [0, 1, 2].map(k => g.attributes.position.array[3 * i + k]);
  P.auto = () => { const m = mag.reduce((a, b) => Math.max(a, b), 0); return m > 0 ? size * 0.06 / m : 0; };
  P.set = o => {
    Object.assign(P, o);
    if ('shape' in o) mag = mags();
    const v = P.by === 'stress' ? F.vm : mag; P.max = v[top()] || 0; P.peak = top();
    g.attributes.val.array.set(v); g.attributes.val.needsUpdate = true; mat.uniforms.hi.value = P.max || 1;
    cancelAnimationFrame(raf); raf = 0; place(1);
    if (P.play) { const t0 = performance.now(), step = t => { place(P.by === 'stress' ? (1 - Math.cos((t - t0) / 380)) / 2 : Math.sin((t - t0) / 260)); if (P.onmove) P.onmove(); raf = requestAnimationFrame(step); }; raf = requestAnimationFrame(step); }
  };
  P.top = () => where(P.peak);
  P.probe = (x, y) => {
    const r = cv.getBoundingClientRect(), cam = c.camera();
    ray.setFromCamera(new THREE.Vector2((x - r.left) / r.width * 2 - 1, 1 - (y - r.top) / r.height * 2), cam);
    const h = ray.intersectObject(mesh, false)[0];
    if (!h) return null;
    const { a, b, c: d } = h.face, w = new THREE.Vector3(), q = i => new THREE.Vector3(...where(i)), v = P.by === 'stress' ? F.vm : mag;
    THREE.Triangle.getBarycoord(h.point, q(a), q(b), q(d), w);
    return { p: h.point.toArray(), v: v[a] * w.x + v[b] * w.y + v[d] * w.z };
  };
  P.end = () => { cancelAnimationFrame(raf); scene.remove(mesh); g.dispose(); mat.dispose(); part.plot = false; c.applyLook(); };
  part.plot = true; c.applyLook();
  return P;
}
