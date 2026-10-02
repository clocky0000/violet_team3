import {cpSync, mkdirSync, writeFileSync} from 'node:fs';
mkdirSync('dist/client', {recursive:true});
mkdirSync('dist/server', {recursive:true});
cpSync('build/web', 'dist/client', {recursive:true});
cpSync('hosting/worker.mjs', 'dist/server/index.js');
writeFileSync('dist/server/package.json', JSON.stringify({type:'module'}));
writeFileSync('dist/server/wrangler.json', JSON.stringify({
  name:'sellune-violet', main:'index.js', compatibility_date:'2026-09-01',
  assets:{directory:'../client', binding:'ASSETS', not_found_handling:'single-page-application', run_worker_first:['/api/*','/uploads/*']}
}, null, 2));
