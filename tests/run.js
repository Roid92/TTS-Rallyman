// Runs tests/*_test.lua against the bundled mod scripts in fengari (Lua VM for Node).
//
// Each test file starts with "-- target: <stub file in tts-stubs>". The stub is bundled with
// luabundle exactly like the VS Code extension does on Save & Play (search path <repo>/?.lua),
// then tts_mock.lua, the bundle and the test file are loaded into a fresh Lua state.
// An optional "-- data: <repo path>" header line loads a Lua data file into global TEST_DATA.
//
// Usage: node run.js [filter]   (filter = substring of the test file name)

const fs = require('fs');
const path = require('path');
const {bundleString} = require('luabundle');
const {lua, lauxlib, lualib, to_luastring} = require('fengari');

const TESTS = __dirname;
const ROOT = path.resolve(TESTS, '..');
const filter = process.argv[2] || '';

function runFile(file) {
  const testSrc = fs.readFileSync(path.join(TESTS, file), 'utf8');
  const m = testSrc.match(/^--\s*target:\s*(.+?)\s*$/m);
  if (!m) return [{name: file, ok: false, msg: 'missing "-- target: <stub>" header'}];
  const stub = m[1];
  let bundle;
  try {
    bundle = bundleString(fs.readFileSync(path.join(ROOT, 'tts-stubs', stub), 'utf8'), {
      paths: [path.join(ROOT, '?.lua')],
      isolate: true,
      rootModuleName: stub,
    });
  } catch (err) {
    return [{name: `${file} (bundling ${stub})`, ok: false, msg: err.message}];
  }

  const L = lauxlib.luaL_newstate();
  lualib.luaL_openlibs(L);
  const chunks = [
    ['tts_mock.lua', fs.readFileSync(path.join(TESTS, 'tts_mock.lua'), 'utf8')],
    [stub, bundle],
  ];
  // "-- data: <repo path>" loads a Lua data file (one that returns a value) into global TEST_DATA.
  const data = testSrc.match(/^--\s*data:\s*(.+?)\s*$/m);
  if (data) {
    chunks.push([data[1], 'TEST_DATA = (function(...)\n' + fs.readFileSync(path.join(ROOT, data[1]), 'utf8') + '\nend)()']);
  }
  chunks.push(
    [file, testSrc],
    ['runner', 'RESULTS = mock_run_tests()'],
  );
  for (const [name, src] of chunks) {
    if (lauxlib.luaL_loadbuffer(L, to_luastring(src), null, to_luastring('@' + name)) !== 0 ||
        lua.lua_pcall(L, 0, 0, 0) !== 0) {
      return [{name: `${file} (loading ${name})`, ok: false, msg: lua.lua_tojsstring(L, -1)}];
    }
  }
  lua.lua_getglobal(L, to_luastring('RESULTS'));
  const results = JSON.parse(lua.lua_tojsstring(L, -1));
  return results.map(r => ({...r, name: `${file}::${r.name}`}));
}

const files = fs.readdirSync(TESTS).filter(f => f.endsWith('_test.lua') && f.includes(filter)).sort();
let failed = 0, total = 0;
for (const file of files) {
  for (const r of runFile(file)) {
    total++;
    if (r.ok) console.log(`PASS ${r.name}`);
    else { failed++; console.log(`FAIL ${r.name}\n     ${r.msg}`); }
  }
}
console.log(`\n${total - failed}/${total} passed`);
process.exit(failed === 0 && total > 0 ? 0 : 1);
