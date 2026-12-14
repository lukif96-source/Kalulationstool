# PV-Kalkulation SOLPRO · peter.at

Kalk-Tool mit drei Modi (Leichte Kalk, Detail, Nachkalk), Anmeldung, zentraler Speicherung aller Kalks
in Supabase, Verlauf jeder Änderung und Admin-Konsole.

| Datei | Inhalt |
|---|---|
| `index.html` | das Tool |
| `config.js` | Verbindung zu Supabase: Projekt-URL und öffentlicher Schlüssel |
| `lib/` | Lesemodule für PDF und Excel, Supabase-Client |
| `supabase/01_setup.sql` | Tabellen, Rollen, Rechte, Verlauf, Protokoll |
| `supabase/functions/kalk-admin/index.ts` | Admin-Funktion: Zugang anlegen, Passwort setzen, Zugang löschen |

**Nicht im Repo:** `02_startwerte.sql` mit den internen Erfahrungswerten (EK-Preise, Stunden). Die Datei kommt
separat und wird nur im Supabase-SQL-Editor ausgeführt.

## Einrichtung (einmalig)

### 1. Datenbank
Supabase → **SQL Editor** → *New query* → Inhalt von `supabase/01_setup.sql` einfügen → **Run**.
Danach `02_startwerte.sql` genauso ausführen. Das Setup lässt sich erneut ausführen, ohne Daten zu löschen.

### 2. Anmeldung einstellen
Supabase → **Authentication → Sign In / Providers**
- *Email* eingeschaltet lassen.
- **„Allow new users to sign up“ ausschalten** – Zugänge legt nur der Admin an.
- Mindestlänge für Passwörter auf 10 setzen, falls angeboten.

### 3. Eigenen Admin-Zugang anlegen
Supabase → **Authentication → Users → Add user → Create new user**: E-Mail und Passwort, *Auto Confirm User* an.
Dann im SQL Editor (E-Mail und Name anpassen):

```sql
update public.kalk_personen set rolle = 'admin', name = 'Vorname Nachname'
where email = 'vorname.nachname@solpro.at';
```

### 4. Admin-Funktion bereitstellen
Supabase → **Edge Functions → Deploy a new function → Via Editor**
- Name: `kalk-admin`
- Code aus `supabase/functions/kalk-admin/index.ts` einfügen → **Deploy**
- JWT-Prüfung eingeschaltet lassen (die Funktion wird nur mit dem Login aufgerufen).

Ohne diese Funktion klappt alles außer „Person anlegen“, „Passwort setzen“ und „Löschen“ in der Admin-Konsole.
Personen dann wie in Schritt 3 im Dashboard anlegen und die Rolle in der Admin-Konsole setzen.

### 5. config.js ausfüllen
- **Projekt-URL:** Button *Connect* oben im Dashboard oder *Project Settings → Data API*
- **Publishable key** (beginnt mit `sb_publishable_`): *Project Settings → API Keys*.
  Ältere Projekte ohne neue Schlüssel: den *anon*-Key nehmen, er ist ebenfalls öffentlich.
- **Nie** den *secret key* oder *service_role key* eintragen.

### 6. GitHub Pages
1. Neues Repository anlegen, z. B. `solpro-kalk`.
2. Alle Dateien dieses Ordners hochladen (*Add file → Upload files*), **ohne** `02_startwerte.sql`.
3. *Settings → Pages*: Source *Deploy from a branch*, Branch `main`, Ordner `/ (root)` → *Save*.
4. Nach ein bis zwei Minuten läuft das Tool unter `https://<konto>.github.io/<repository>/`.

Die Seite selbst ist bei GitHub Pages öffentlich abrufbar, auch aus einem privaten Repository
(außer mit GitHub Enterprise). Das ist so gewollt: Im Repo liegen keine Preise und keine Projektdaten.
Alles Interne liegt in Supabase hinter dem Login, die Rechte prüft die Datenbank.

### 7. Adresse in Supabase eintragen
Supabase → **Authentication → URL Configuration → Site URL** = Adresse aus Schritt 6.

### 8. Loslegen
Tool öffnen → anmelden → **Admin-Konsole → Personen anlegen** und Rollen vergeben.
Bestehende Kalks aus der claude.ai-Fassung: dort *Projekt → Projektdatei sichern*, hier *Projektdatei öffnen*.

## Rollen

| Rolle | darf |
|---|---|
| Lesen | alle Projekte, Stände und Erfahrungswerte ansehen, nichts ändern |
| Kalkulation | zusätzlich Projekte anlegen, alle Projekte bearbeiten, eigene archivieren |
| Admin | alles, dazu Rollen vergeben, Erfahrungswerte ändern, Archiv, endgültig löschen, Protokoll |

Neue Zugänge stehen auf *Wartet auf Freigabe* und sehen nichts. *Gesperrt* nimmt den Zugriff.
Mindestens ein Admin bleibt immer, das prüft die Datenbank.

## Speichern und Verlauf
- Jede Kalk wird rund 2,5 Sekunden nach der letzten Eingabe gespeichert. Jede gespeicherte Änderung bleibt
  als Stand erhalten: *Projekt → Verlauf*, dort lässt sich jeder Stand wiederherstellen.
- Bearbeiten zwei Personen dieselbe Kalk, überschreibt das Tool nichts: Es meldet den Konflikt, dann
  *Neu laden* oder *Als Kopie speichern*.
- Erfahrungswerte ändern nur Admins. Jede Änderung ist ein neuer Stand, wiederherstellbar in der Admin-Konsole.
- Das Protokoll in der Admin-Konsole zeigt Rollen, Zugänge, Archivierungen, Löschungen und Erfahrungswerte.

## Sicherheit und Datenschutz
- Row Level Security ist auf allen Tabellen aktiv. Das Tool spricht die Datenbank nur über die Funktionen
  aus `01_setup.sql` an.
- Region Frankfurt. Auftragsverarbeitungsvertrag mit Supabase über GF bzw. Datenschutz abschließen.
- SOLPRO KI-Richtlinie: keine Adressen, Ansprechpartner oder Zählpunkte in die Kalk. Der Import übernimmt sie nicht.
- Passwort vergessen: Der Admin setzt in der Admin-Konsole ein neues Startpasswort. Für Selbst-Reset per Mail
  bräuchte Supabase einen eigenen Mailversand (SMTP).
- Supabase Free pausiert Projekte nach einer Woche mit wenig Aktivität und macht keine täglichen Backups.
  Für den laufenden Betrieb den Pro-Plan erwägen.

## Neue Version einspielen
`index.html` und bei Bedarf `lib/` im Repository ersetzen. Änderungen an der Datenbank kommen als eigene SQL-Datei.
