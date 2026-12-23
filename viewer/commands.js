import { FORMS } from './features.js';

export function registry(c) {
  const { wb, live, st, T, F, act } = c, parts = () => live.doc.parts.length, some = () => parts() > 0, chosen = () => st.sel.size > 0;
  const HINT = { Box: 'A rectangular block', Cylinder: 'A round bar', Cone: 'A pointed cone', Sphere: 'A ball', Torus: 'A ring', Extrude: 'Turn a sketch into a body, a boss or a cut', 'Revolve sketch': 'Spin a sketch around its Y axis', Loft: 'Blend from one sketch to another on a different plane', Sweep: 'Carry a bar, a tube or a sketched section along a path', 'Round boss': 'Raise a round boss on a face', 'Round pocket': 'Sink a round pocket into a face', Hole: 'Plain, clearance, counterbore, countersink, tapped and insert holes', 'Hole pattern': 'A grid or bolt circle of holes', Thread: 'A metric thread on a shaft', 'Retaining-ring groove': 'A DIN 471 or 472 groove', Keyway: 'A keyway in a shaft or bore', Fillet: 'Round off edges', Chamfer: 'Bevel edges', Shell: 'Hollow the body, leaving chosen faces open', Draft: 'Tilt faces for a mould', 'Offset body': 'Grow or shrink the whole body', 'Offset plane': 'A sketch plane at a distance from a face', Move: 'Shift a body by exact amounts', Rotate: 'Turn a body about an axis', Mirror: 'Reflect a body about a plane or flat face', Combine: 'Join, cut or intersect two bodies', Pattern: 'Copies in rows or around a circle', 'Sheet metal': 'A bent bracket with a flange', 'Socket head screw': 'ISO 4762 screw with its thread', 'Ball bearing': 'A 608 bearing ring', 'Spur gear': 'An involute gear' };
  const PLACE = { 'Extrude': ['Model', 'Create'], 'Revolve sketch': ['Model', 'Create'], Loft: ['Model', 'Create'], Sweep: ['Model', 'Create'], 'Round boss': ['Model', 'Create'], 'Round pocket': ['Model', 'Create'], 'Sheet metal': ['Model', 'Create'], Hole: ['Model', 'Features'], 'Hole pattern': ['Model', 'Features'], Thread: ['Model', 'Features'], 'Retaining-ring groove': ['Model', 'Features'], Keyway: ['Model', 'Features'], Fillet: ['Model', 'Modify'], Chamfer: ['Model', 'Modify'], Shell: ['Model', 'Modify'], Draft: ['Model', 'Modify'], 'Offset body': ['Model', 'Modify'], Combine: ['Model', 'Bodies'], Pattern: ['Model', 'Bodies'], Mirror: ['Model', 'Bodies'], Move: ['Model', 'Bodies'], Rotate: ['Model', 'Bodies'], 'Offset plane': ['Model', 'Sketch'] };
  const SHORT = { 'Revolve sketch': 'Revolve', 'Round boss': 'Boss', 'Round pocket': 'Pocket', 'Retaining-ring groove': 'Groove', 'Hole pattern': 'Pattern', 'Offset body': 'Offset', 'Offset plane': 'Plane', 'Sheet metal': 'Sheet', 'Socket head screw': 'Screw', 'Ball bearing': 'Bearing', 'Spur gear': 'Gear' };
  const KEY = { Extrude: 'Shift+E', Hole: 'Shift+H', Fillet: 'Shift+F', Chamfer: 'Shift+C', Move: 'Shift+M' };
  const NEED = { sketch: 'Draw a sketch first', face: 'Make a body first', cyl: 'Make a body first', edge: 'Make a body first', part: 'Make a body first', parts: 'Two bodies are needed' };
  const forms = FORMS.filter(f => !f.group && (!f.family || FORMS.find(x => x.family === f.family) === f)).map(f => {
    const name = f.family || f.name, fam = f.family ? FORMS.filter(x => x.family === f.family) : [f], [tab, group] = PLACE[name] || ['Model', 'Create'];
    return { id: `form:${name}`, label: name, short: SHORT[name], icon: f.icon, tab, group, hint: HINT[name], key: KEY[name], words: fam.map(x => `${x.name} ${x.as || ''}`).join(' '), when: () => fam.some(wb.possible), need: f.two && !f.path ? 'Draw two sketches on different planes first' : NEED[f.on], on: () => !!wb.form && wb.form.edit == null && fam.includes(wb.form.f), run: () => { const s = fam.find(x => wb.usable(x)) || fam.find(wb.possible); wb.start(s); } };
  });
  const of = g => FORMS.filter(f => f.group === g).map(f => ({ name: f.name, icon: f.icon, run: () => wb.start(f) }));
  const pick = names => names.map(n => forms.find(f => f.label === n));
  const sketch = () => { const e = wb.ents[0], f = e && e.kind === 'face' && (live.doc.faces[e.part.node] || [])[e.id]; if (f && f.frame) return wb.sketchOn(); const r = document.querySelector('[data-cmd="sketch"]'), b = r ? r.getBoundingClientRect() : { left: innerWidth / 2, bottom: innerHeight / 3 }; c.menu(b.left, b.bottom + 4, sketchPlaces()); };
  const planes = () => live.doc.nodes.filter(n => n.op === 'plane');
  const sketchPlaces = () => [{ head: 'Sketch on' }, ...[['xy', 'Top plane, XY'], ['xz', 'Front plane, XZ'], ['yz', 'Side plane, YZ']].map(([k, n]) => ({ name: n, icon: 'plane', run: () => wb.sk.open({ world: k }) })), ...planes().map(n => ({ name: wb.nameOf(n), icon: 'plane', run: () => wb.sk.open({ node: n.id }) })), ...(some() ? [{ name: 'A face you select', icon: 'sketch', run: () => { c.mode('face'); c.toast('Select a flat face, then press Sketch'); } }] : [])];
  return [
    { id: 'sketch', label: 'Sketch', icon: 'sketch', tab: 'Model', group: 'Sketch', key: 'Shift+S', hint: 'Draw on the selected face or a plane', run: sketch },
    ...pick(['Offset plane']),
    { id: 'primitive', label: 'Primitive', short: 'Body', icon: 'box', tab: 'Model', group: 'Create', hint: 'Box, cylinder, cone, sphere or torus', more: () => of('Primitive'), run: () => {} },
    ...pick(['Extrude', 'Revolve sketch', 'Loft', 'Sweep', 'Round boss', 'Round pocket', 'Sheet metal']),
    { id: 'standard', label: 'Standard part', short: 'Standard', icon: 'screw', tab: 'Model', group: 'Create', hint: 'Screws, bearings and gears', more: () => of('Standard part'), run: () => {} },
    ...pick(['Hole', 'Hole pattern', 'Thread', 'Retaining-ring groove', 'Keyway', 'Fillet', 'Chamfer', 'Shell', 'Draft', 'Offset body', 'Combine', 'Pattern', 'Mirror', 'Move', 'Rotate']),
    { id: 'param', label: 'New parameter', short: 'Parameter', icon: 'param', tab: 'Model', group: 'Design', hint: 'A named size that features can share', run: () => T.param() },
    { id: 'material', label: 'Material', icon: 'material', tab: 'Model', group: 'Design', hint: 'Set what the selected bodies are made of', when: some, need: 'Make a body first', run: T.material },
    { id: 'appearance', label: 'Appearance', icon: 'colour', tab: 'Model', group: 'Design', hint: 'Set how the selected bodies look', when: some, need: 'Make a body first', run: T.appearance },

    { id: 'insert', label: 'Insert design', short: 'Insert', icon: 'insert', tab: 'Assembly', group: 'Bodies', hint: 'Bring the bodies of another design into this one', run: F.insert },
    { id: 'standard2', label: 'Insert standard part', short: 'Standard', icon: 'screw', tab: 'Assembly', group: 'Bodies', hint: 'Screws, bearings and gears', more: () => of('Standard part'), run: () => {} },
    { id: 'align', label: 'Align', icon: 'align', tab: 'Assembly', group: 'Position', key: 'Shift+A', hint: 'Bring a face or axis of one body onto another', when: () => parts() > 1, need: 'Two bodies are needed', run: T.align, on: () => !!wb.tool && wb.tool.title === 'Align' },
    { id: 'amove', label: 'Move body', short: 'Move', icon: 'move', tab: 'Assembly', group: 'Position', hint: 'Shift a body by exact amounts', when: some, need: 'Make a body first', run: () => wb.start(FORMS.find(f => f.name === 'Move')) },
    { id: 'arotate', label: 'Rotate body', short: 'Rotate', icon: 'rotate', tab: 'Assembly', group: 'Position', hint: 'Turn a body about an axis', when: some, need: 'Make a body first', run: () => wb.start(FORMS.find(f => f.name === 'Rotate')) },
    { id: 'motion', label: 'Motion', icon: 'motion', tab: 'Assembly', group: 'Position', hint: 'Turn or slide bodies and find where they collide', words: 'joint hinge revolute slider swing rotate animate mechanism collision', when: some, need: 'Make a body first', on: () => !!wb.tool && wb.tool.title === 'Motion', run: T.motion },
    { id: 'rename', label: 'Rename body', short: 'Rename', icon: 'rename', tab: 'Assembly', group: 'Bodies', hint: 'Give the selected body a name', when: () => st.sel.size === 1, need: 'Select a body first', run: T.rename },
    { id: 'explode', label: 'Explode', icon: 'explode', tab: 'Assembly', group: 'Show', key: 'E', hint: 'Spread the bodies apart', when: some, need: 'Make a body first', on: () => st.expT > 0.5, run: act.explode },
    { id: 'isolate', label: 'Isolate', icon: 'isolate', tab: 'Assembly', group: 'Show', hint: 'Show only the selected bodies', when: () => chosen() || !!st.iso, need: 'Select a body first', on: () => !!st.iso, run: act.isolate },
    { id: 'aclash', label: 'Check for overlaps', short: 'Overlaps', icon: 'clash', tab: 'Assembly', group: 'Check', hint: 'Find bodies that cut into each other', when: () => parts() > 1, need: 'Two bodies are needed', run: T.clash },

    { id: 'measure', label: 'Measure', icon: 'measure', tab: 'Inspect', group: 'Measure', key: 'M', hint: 'Distance and angle between any two things', words: 'distance length angle clearance ruler', when: some, need: 'Make a body first', on: () => !!wb.tool && wb.tool.title === 'Measure', run: () => wb.tool && wb.tool.title === 'Measure' ? wb.tool.close() : T.measure() },
    { id: 'mass', label: 'Mass properties', short: 'Mass', icon: 'mass', tab: 'Inspect', group: 'Measure', hint: 'Volume, mass, centre and inertia', words: 'weight volume inertia centroid', when: some, need: 'Make a body first', run: T.mass },
    { id: 'section', label: 'Section view', short: 'Section', icon: 'section', tab: 'Inspect', group: 'View', key: 'S', hint: 'Cut the model open', when: some, need: 'Make a body first', on: () => st.sec, run: act.section },
    { id: 'clash', label: 'Interference', icon: 'clash', tab: 'Inspect', group: 'Check', hint: 'Find bodies that cut into each other', words: 'collision overlap', when: () => parts() > 1, need: 'Two bodies are needed', run: T.clash },
    { id: 'wall', label: 'Thinnest wall', short: 'Wall', icon: 'wall', tab: 'Inspect', group: 'Check', hint: 'The smallest thickness, certified', words: 'thickness', when: some, need: 'Make a body first', run: T.wall },
    { id: 'zone', label: 'Tolerance study', short: 'Tolerance', icon: 'zone', tab: 'Inspect', group: 'Check', hint: 'Certify the body over every toleranced size', when: some, need: 'Make a body first', run: T.zone },
    { id: 'checks', label: 'Manufacturing checks', short: 'Making', icon: 'check', tab: 'Inspect', group: 'Check', hint: 'Can it be milled, turned or printed, and does it meet the standards', words: 'mill lathe fdm sla dfm neighbours clearance', when: some, need: 'Make a body first', on: () => document.body.classList.contains('showchecks'), run: T.checks },

    { id: 'load', label: 'Static load', short: 'Load', icon: 'load', tab: 'Simulate', group: 'Strength', hint: 'Stress and deflection under a force', words: 'stress fea fem force strength deflection', when: some, need: 'Make a body first', run: T.load },
    { id: 'modes', label: 'Vibration modes', short: 'Modes', icon: 'modes', tab: 'Simulate', group: 'Vibration', hint: 'Natural frequencies', words: 'frequency modal resonance fea', when: some, need: 'Make a body first', run: T.modes },
    { id: 'smaterial', label: 'Set material', short: 'Material', icon: 'material', tab: 'Simulate', group: 'Set up', hint: 'Set what the selected bodies are made of', when: some, need: 'Make a body first', run: T.material },

    ...[['step', 'STEP', 'export', 'Exact solid for any CAD or CAM system'], ['3mf', '3MF', 'export', 'For 3D printing'], ['stl', 'STL', 'export', 'For 3D printing']].map(([k, n, i, h]) => ({ id: `x${k}`, label: `Export ${n}`, short: n, icon: i, tab: 'Output', group: 'Export', hint: h, when: some, need: 'Make a body first', run: () => F.export(k) })),
    { id: 'xflat', label: 'Export flat pattern', short: 'Flat', icon: 'sheet', tab: 'Output', group: 'Drawing', hint: 'Unfolded sheet metal as DXF', when: some, need: 'Make a body first', run: () => F.export('flat') },
    { id: 'xdxf', label: 'Drawing', icon: 'drawing', tab: 'Output', group: 'Drawing', hint: 'Three dimensioned views as DXF', when: some, need: 'Make a body first', run: () => T.drawing() },
    { id: 'shot', label: '4K picture', short: 'Picture', icon: 'camera', tab: 'Output', group: 'Images', hint: 'Save the view as a 3840 × 2160 image', when: some, need: 'Make a body first', run: act.shot },

    { id: 'new', label: 'New design', icon: 'file', hint: 'Start an empty design', group: 'File', run: F.create },
    { id: 'open', label: 'Open', icon: 'folder', key: 'Ctrl+O', hint: 'Open another design', group: 'File', run: () => F.browse() },
    { id: 'import', label: 'Open a file from disk', icon: 'import', hint: 'STEP, STP, BCD or BCAD', words: 'import step', group: 'File', run: F.bring },
    { id: 'copy', label: 'Save a copy', icon: 'copy', key: 'Ctrl+Shift+S', hint: 'Copy this design under a new name', group: 'File', run: F.copy },
    { id: 'frename', label: 'Rename design', icon: 'rename', hint: 'Change the name of this design', group: 'File', run: F.rename },
    { id: 'history', label: 'Version history', icon: 'history', hint: 'Return to any earlier version', group: 'File', run: F.history },
    { id: 'export', label: 'Export', icon: 'export', key: 'Ctrl+E', hint: 'STEP, 3MF, STL, OBJ, DXF', group: 'File', when: some, need: 'Make a body first', run: () => F.export() },
    { id: 'all', label: 'All designs', icon: 'home', hint: 'Go to the start page', group: 'File', run: () => { location.href = '/'; } },
    { id: 'units', label: 'Switch between millimetres and inches', icon: 'measure', hint: 'Changes how sizes are shown and typed', words: 'units mm inch', group: 'View', run: act.units },
    { id: 'theme', label: 'Light or dark', icon: 'theme', hint: 'Change the studio', group: 'View', run: act.theme },
    { id: 'fit', label: 'Fit', icon: 'fit', key: 'F', hint: 'Zoom to the selection or to everything', group: 'View', run: act.fit },
    { id: 'all-on', label: 'Show everything', icon: 'eye', key: 'U', hint: 'Bring back hidden bodies', group: 'View', run: act.reveal },
    { id: 'assistant', label: 'Assistant', icon: 'ai', hint: 'Ask for a change in plain words', group: 'View', run: act.assistant },
    { id: 'keys', label: 'Keyboard and mouse', icon: 'help', key: '?', hint: 'Every shortcut', group: 'Help', run: () => c.help() }
  ];
}
