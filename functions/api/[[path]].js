// Cloudflare Pages Function — handles every request under /api/*
// Bindings (see wrangler.toml): DB = D1 database, BUCKET = R2 bucket
// Secret: ADMIN_TOKEN (required for any write)  ->  npx wrangler pages secret put ADMIN_TOKEN

const COLS = {
  skills: ['cat', 'items', 'sort', 'sample'],
  experiences: ['role', 'org', 'period', 'type', 'descr', 'sort', 'sample'],
  projects: ['title', 'category', 'descr', 'tech', 'image', 'link', 'sample'],
  certificates: ['title', 'issuer', 'issued', 'pdf', 'pdf_name'],
};
const ORDER = { skills: 'sort, created_at', experiences: 'sort, created_at', projects: 'created_at', certificates: 'created_at' };
const PROFILE = ['name_th', 'name_en', 'bio_th', 'bio_en', 'gpax', 'email', 'phone', 'photo',
  'degree_th', 'degree_en', 'faculty_th', 'faculty_en', 'level', 'major_th', 'major_en',
  'uni_th', 'uni_en', 'years', 'hs_th', 'hs_en'];
const FILE_FIELDS = ['image', 'pdf', 'photo'];
const MAX_SIZE = 10 * 1024 * 1024;
const PREFIX = '/api/files/';

const json = (data, status = 200) =>
  new Response(JSON.stringify(data), { status, headers: { 'content-type': 'application/json; charset=utf-8' } });

const authed = (req, env) =>
  !!env.ADMIN_TOKEN && req.headers.get('authorization') === `Bearer ${env.ADMIN_TOKEN}`;

const values = (body, keys) => keys.map((k) => {
  const v = body[k];
  if (v === undefined || v === null) return null;
  if (typeof v === 'boolean') return v ? 1 : 0;
  if (typeof v === 'object') return JSON.stringify(v);
  return v;
});

// Delete R2 objects that a row no longer points to
async function cleanup(env, oldRow, newBody) {
  if (!oldRow) return;
  for (const f of FILE_FIELDS) {
    const old = oldRow[f];
    if (typeof old === 'string' && old.startsWith(PREFIX) && (!newBody || newBody[f] !== old)) {
      await env.BUCKET.delete(old.slice(PREFIX.length));
    }
  }
}

export async function onRequest({ request, env, params }) {
  const seg = [].concat(params.path || []);
  const [a, b] = seg;
  const m = request.method;

  try {
    if (a === 'health') return json({ ok: true });

    // Public file download from R2
    if (a === 'files' && m === 'GET') {
      const key = seg.slice(1).join('/');
      const obj = await env.BUCKET.get(key);
      if (!obj) return new Response('Not found', { status: 404 });
      const h = new Headers();
      obj.writeHttpMetadata(h);
      h.set('etag', obj.httpEtag);
      h.set('cache-control', 'public, max-age=31536000, immutable');
      h.set('x-content-type-options', 'nosniff');
      return new Response(obj.body, { headers: h });
    }

    // Everything at once for the page
    if (a === 'all' && m === 'GET') {
      const out = { profile: (await env.DB.prepare('SELECT * FROM profile WHERE id = 1').first()) || {} };
      for (const t of Object.keys(COLS)) {
        const { results } = await env.DB.prepare(`SELECT * FROM ${t} ORDER BY ${ORDER[t]}`).all();
        out[t] = results;
      }
      return json(out);
    }

    if (a === 'login' && m === 'POST') {
      return authed(request, env) ? json({ ok: true }) : json({ error: 'unauthorized' }, 401);
    }

    // ---- all writes below need the admin token ----
    if (m !== 'GET' && !authed(request, env)) return json({ error: 'unauthorized' }, 401);

    if (a === 'profile' && m === 'PUT') {
      const body = await request.json();
      const keys = PROFILE.filter((k) => k in body);
      if (keys.length) {
        const old = await env.DB.prepare('SELECT * FROM profile WHERE id = 1').first();
        await env.DB.prepare(`UPDATE profile SET ${keys.map((k) => `${k} = ?`).join(', ')} WHERE id = 1`)
          .bind(...values(body, keys)).run();
        if ('photo' in body) await cleanup(env, { photo: old?.photo }, body);
      }
      return json({ ok: true });
    }

    if (a === 'upload' && m === 'POST') {
      const fd = await request.formData();
      const file = fd.get('file');
      const kind = fd.get('kind') === 'pdf' ? 'pdf' : 'img';
      if (!file || typeof file === 'string') return json({ error: 'no file' }, 400);
      if (file.size > MAX_SIZE) return json({ error: 'file too large (max 10 MB)' }, 413);
      const ok = kind === 'pdf' ? file.type === 'application/pdf' : /^image\/(png|jpeg|webp|gif)$/.test(file.type);
      if (!ok) return json({ error: 'unsupported file type' }, 415);
      const ext = kind === 'pdf' ? 'pdf' : ({ 'image/jpeg': 'jpg', 'image/png': 'png', 'image/webp': 'webp', 'image/gif': 'gif' })[file.type];
      const key = `${kind}/${crypto.randomUUID()}.${ext}`;
      await env.BUCKET.put(key, await file.arrayBuffer(), { httpMetadata: { contentType: file.type } });
      return json({ url: PREFIX + key });
    }

    if (COLS[a]) {
      const cols = COLS[a];
      if (m === 'POST' && !b) {
        const body = await request.json();
        const id = crypto.randomUUID();
        await env.DB.prepare(`INSERT INTO ${a} (id, ${cols.join(', ')}) VALUES (?${', ?'.repeat(cols.length)})`)
          .bind(id, ...values(body, cols)).run();
        return json({ id });
      }
      if ((m === 'PUT' || m === 'DELETE') && b) {
        const old = await env.DB.prepare(`SELECT * FROM ${a} WHERE id = ?`).bind(b).first();
        if (!old) return json({ error: 'not found' }, 404);
        if (m === 'PUT') {
          const body = await request.json();
          await env.DB.prepare(`UPDATE ${a} SET ${cols.map((c) => `${c} = ?`).join(', ')} WHERE id = ?`)
            .bind(...values(body, cols), b).run();
          await cleanup(env, old, body);
        } else {
          await env.DB.prepare(`DELETE FROM ${a} WHERE id = ?`).bind(b).run();
          await cleanup(env, old, null);
        }
        return json({ ok: true });
      }
    }

    return json({ error: 'not found' }, 404);
  } catch (e) {
    return json({ error: String(e?.message || e) }, 500);
  }
}
