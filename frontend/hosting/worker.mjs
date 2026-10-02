const BACKEND = 'http://ec2-43-201-80-37.ap-northeast-2.compute.amazonaws.com:8080';
const IMAGE_ORIGINS = new Set([BACKEND, 'http://43.201.80.37:8080']);

function publicImages(value, origin) {
  if (typeof value === 'string') {
    try {
      const url = new URL(value);
      if (IMAGE_ORIGINS.has(url.origin) && url.pathname.startsWith('/uploads/')) {
        return origin + url.pathname + url.search;
      }
    } catch {}
    return value;
  }
  if (Array.isArray(value)) return value.map(item => publicImages(item, origin));
  if (value && typeof value === 'object') return Object.fromEntries(Object.entries(value).map(([key, item]) => [key, publicImages(item, origin)]));
  return value;
}

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    if (!url.pathname.startsWith('/api/') && !url.pathname.startsWith('/uploads/')) {
      return env.ASSETS.fetch(request);
    }
    if (url.pathname.startsWith('/uploads/') && !['GET', 'HEAD'].includes(request.method)) {
      return new Response('Method not allowed', {status: 405});
    }
    const target = new URL(BACKEND);
    target.pathname = url.pathname;
    target.search = url.search;
    const headers = new Headers();
    for (const name of ['accept', 'content-type', 'authorization', 'x-reservation-token']) {
      const value = request.headers.get(name);
      if (value) headers.set(name, value);
    }
    try {
      const response = await fetch(target, {
        method: request.method, headers,
        body: ['GET', 'HEAD'].includes(request.method) ? undefined : request.body,
        redirect: 'manual',
      });
      if (response.status >= 300 && response.status < 400) {
        return Response.json({message: '서버 연결 주소를 확인해 주세요.'}, {status: 502});
      }
      const outputHeaders = new Headers();
      outputHeaders.set('Content-Type', response.headers.get('Content-Type') ?? 'application/octet-stream');
      outputHeaders.set('Cache-Control', 'no-store');
      outputHeaders.set('X-Content-Type-Options', 'nosniff');
      if (request.method === 'HEAD' || [204, 304].includes(response.status)) {
        return new Response(null, {status: response.status, headers: outputHeaders});
      }
      if (response.headers.get('Content-Type')?.includes('application/json')) {
        const body = publicImages(await response.json(), url.origin);
        return new Response(JSON.stringify(body), {status: response.status, headers: outputHeaders});
      }
      return new Response(response.body, {status: response.status, headers: outputHeaders});
    } catch {
      return Response.json({message: '서버에 연결할 수 없습니다. 잠시 후 다시 시도해 주세요.'}, {status: 502});
    }
  },
};
