// Supabase Edge Function „kalk-admin“ für die PV-Kalkulation (SOLPRO)
// Legt Zugänge an, setzt Passwörter und löscht Zugänge – nur für Personen mit der Rolle „admin“.
// Der geheime Schlüssel steht nur hier in Supabase zur Verfügung, nie im Browser oder im Repo.
// Bereitstellen: Supabase-Dashboard → Edge Functions → Deploy a new function → Via Editor,
// Name „kalk-admin“, diesen Code einfügen, „Verify JWT“ eingeschaltet lassen.
import { createClient } from 'npm:@supabase/supabase-js@2';

const CORS = {
  'Access-Control-Allow-Origin': Deno.env.get('KALK_ORIGIN') ?? '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
  'Access-Control-Allow-Methods': 'POST, OPTIONS',
};

function antwort(body: unknown, status = 200): Response {
  return new Response(JSON.stringify(body), { status, headers: { ...CORS, 'Content-Type': 'application/json' } });
}

function geheimerSchluessel(): string {
  const keys = Deno.env.get('SUPABASE_SECRET_KEYS');
  if (keys) {
    try {
      const k = JSON.parse(keys) as Record<string, string>;
      if (k.default) return k.default;
      const erster = Object.values(k)[0];
      if (typeof erster === 'string') return erster;
    } catch (_) {
      // weiter mit dem bisherigen Schlüssel
    }
  }
  return Deno.env.get('SUPABASE_SERVICE_ROLE_KEY') ?? '';
}

const passwortOk = (p: unknown): p is string => typeof p === 'string' && p.length >= 10 && p.length <= 72;

Deno.serve(async (req: Request): Promise<Response> => {
  if (req.method === 'OPTIONS') return new Response('ok', { headers: CORS });
  if (req.method !== 'POST') return antwort({ error: 'Nur POST.' }, 405);

  const admin = createClient(Deno.env.get('SUPABASE_URL') ?? '', geheimerSchluessel(), {
    auth: { persistSession: false, autoRefreshToken: false },
  });

  const token = (req.headers.get('Authorization') ?? '').replace(/^Bearer\s+/i, '');
  if (!token) return antwort({ error: 'Nicht angemeldet.' }, 401);
  const { data: u, error: ue } = await admin.auth.getUser(token);
  if (ue || !u?.user) return antwort({ error: 'Nicht angemeldet.' }, 401);

  const { data: ich } = await admin.from('kalk_personen').select('id, email, rolle').eq('id', u.user.id).maybeSingle();
  if (!ich || ich.rolle !== 'admin') return antwort({ error: 'Nur für Admins.' }, 403);

  let body: Record<string, unknown> = {};
  try {
    body = await req.json();
  } catch (_) {
    return antwort({ error: 'Ungültige Anfrage.' }, 400);
  }

  const protokoll = (aktion: string, objekt: string, details: Record<string, unknown> = {}) =>
    admin.from('kalk_protokoll').insert({ person: ich.id, person_email: ich.email, aktion, objekt, details });

  switch (body.aktion) {
    case 'anlegen': {
      const email = String(body.email ?? '').trim().toLowerCase();
      const name = String(body.name ?? '').trim().slice(0, 120);
      if (!/^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(email)) return antwort({ error: 'E-Mail-Adresse prüfen.' }, 400);
      if (!passwortOk(body.passwort)) return antwort({ error: 'Das Passwort braucht 10 bis 72 Zeichen.' }, 400);
      const { data, error } = await admin.auth.admin.createUser({
        email,
        password: body.passwort,
        email_confirm: true,
        user_metadata: { name },
      });
      if (error || !data?.user) return antwort({ error: error?.message ?? 'Anlegen fehlgeschlagen.' }, 400);
      await protokoll('Person angelegt', email, { name });
      return antwort({ id: data.user.id });
    }
    case 'passwort': {
      const id = String(body.id ?? '');
      if (!passwortOk(body.passwort)) return antwort({ error: 'Das Passwort braucht 10 bis 72 Zeichen.' }, 400);
      const { data: p } = await admin.from('kalk_personen').select('email').eq('id', id).maybeSingle();
      if (!p) return antwort({ error: 'Person nicht gefunden.' }, 404);
      const { error } = await admin.auth.admin.updateUserById(id, { password: body.passwort });
      if (error) return antwort({ error: error.message }, 400);
      await protokoll('Passwort gesetzt', p.email);
      return antwort({ ok: true });
    }
    case 'loeschen': {
      const id = String(body.id ?? '');
      if (id === ich.id) return antwort({ error: 'Das eigene Konto lässt sich hier nicht löschen.' }, 400);
      const { data: p } = await admin.from('kalk_personen').select('email, rolle').eq('id', id).maybeSingle();
      if (!p) return antwort({ error: 'Person nicht gefunden.' }, 404);
      if (p.rolle === 'admin') return antwort({ error: 'Admins zuerst auf eine andere Rolle setzen.' }, 400);
      const { error } = await admin.auth.admin.deleteUser(id);
      if (error) return antwort({ error: error.message }, 400);
      await protokoll('Person gelöscht', p.email);
      return antwort({ ok: true });
    }
    default:
      return antwort({ error: 'Unbekannte Aktion.' }, 400);
  }
});
