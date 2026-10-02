import test from 'node:test';
import assert from 'node:assert/strict';
import worker from './worker.mjs';

test('API proxy keeps backend fixed and forwards only application headers', async () => {
  const original = globalThis.fetch;
  globalThis.fetch = async (url, options) => {
    assert.equal(url.origin, 'http://ec2-43-201-80-37.ap-northeast-2.compute.amazonaws.com:8080');
    assert.equal(url.pathname, '/api/public/sellers/dev-seller/page');
    assert.equal(options.headers.get('authorization'), 'Bearer test');
    assert.equal(options.headers.get('cookie'), null);
    assert.equal(options.headers.get('oai-sites-authorization'), null);
    return Response.json({profileImageUrl:'http://43.201.80.37:8080/uploads/profile/test.png'});
  };
  try {
    const result = await worker.fetch(new Request('https://example.com/api/public/sellers/dev-seller/page', {
      headers: {'Authorization':'Bearer test', 'Cookie':'private=value', 'OAI-Sites-Authorization':'private'}
    }), {});
    assert.equal(result.status, 200);
    assert.equal(result.headers.get('Cache-Control'), 'no-store');
    assert.equal((await result.json()).profileImageUrl, 'https://example.com/uploads/profile/test.png');
  } finally {globalThis.fetch = original;}
});
test('static requests use assets binding', async () => {
  const response = await worker.fetch(new Request('https://example.com/main.dart.js'), {ASSETS:{fetch:async () => new Response('asset')}});
  assert.equal(await response.text(), 'asset');
});
test('upload proxy does not accept writes', async () => {
  const response = await worker.fetch(new Request('https://example.com/uploads/test', {method:'POST'}), {});
  assert.equal(response.status, 405);
});
