# PV-Kalkulation Tool - Verbesserungsvorschläge

**Projekt:** PV-Kalkulation SOLPRO · peter.at
**Stand:** 14.12.2026
**Ziel:** Einfachere Bedienung, schneller Workflow, bessere Übersicht

---

## 🎯 Priorisierte Verbesserungen (nach Wichtigkeit)

### 1. Dashboard mit Schnellaktionen ⭐⭐⭐⭐⭐
**Aktuell:** Direkt Projektliste beim Login
**Ziel:** Übersichtsseite mit Quick-Links

**Vorgeschlagene Schnellaktionen:**
- [ ] Neue Vorkalkulation (leicht)
- [ ] Neue Vorkalkulation (detail)
- [ ] Neue Nachkalkulation
- [ ] Projekt für peter.at
- [ ] Projekte mit Marge < 20%
- [ ] Offene Angebote

**Umsetzung:**
- Neue Seite "Dashboard" als Startseite nach Login
- Karten für Schnellaktion
- Statistiken (offene Projekte, durchschnittliche Marge, letzte Aktivitäten)
- Farbcodierung für Marge-Warnungen

**Difficulty:** Mittel
**Impact:** Hoch

---

### 2. Projekt-Vorlagen (Templates) ⭐⭐⭐⭐⭐
**Aktuell:** Jedes Projekt von null beginnen
**Ziel:** Vorlagen für häufige Projekttypen

**Vorgeschlagene Vorlagen:**
- [ ] 10kWp Ziegeldach Standard
- [ ] 20kWp Flachdach Standard
- [ ] 50kWp Gewerbe Standard
- [ ] Nachkalkulation Template
- [ ] peter.at Standard-Projekt

**Umsetzung:**
- Button "Aus Vorlage erstellen" auf Dashboard
- Vorlagen speichern in Supabase (Tabelle `kalk_vorlagen`)
- Vorlage enthält: Positionen, Kabel, Standard-Konditionen
- Admin kann Vorlagen bearbeiten

**Difficulty:** Mittel
**Impact:** Sehr hoch

---

### 3. Bessere Filter und Suche ⭐⭐⭐⭐
**Aktuell:** Nur Textsuche
**Ziel:** Mehr Filteroptionen

**Zusätzliche Filter:**
- [ ] Status (in Arbeit, Angebot, Bauphase, abgeschlossen)
- [ ] Modus (leicht, detail, nach)
- [ ] Marge-Bereich (z.B. < 20%, 20-30%, > 30%)
- [ ] Datum (letzter 7 Tage, 30 Tage, Jahr)
- [ ] Agent/Auftraggeber (peter.at, andere)
- [ ] kWp-Bereich (bis 10kWp, 10-50kWp, > 50kWp)

**Umsetzung:**
- Filter-Panel neben oder über Projektliste
- Filter-Kombinationen speichern
- "Filter anwenden" Button

**Difficulty:** Einfach
**Impact:** Hoch

---

### 4. Projekt-Tags / Kategorien ⭐⭐⭐
**Aktuell:** Keine Kategorisierung
**Ziel:** Projekte besser organisieren

**Vorgeschlagene Tags:**
- [ ] Typ: Wohnhaus, Gewerbe, Landwirtschaft
- [ ] Dachtyp: Ziegeldach, Flachdach, Trapezdach
- [ ] Region: Wien, Niederösterreich, Burgenland, etc.
- [ ] Priorität: Hoch, Normal, Niedrig

**Umsetzung:**
- Tags in Projekt-Details hinzufügen
- Tag-Cloud in Projektliste
- Filter nach Tags

**Difficulty:** Einfach
**Impact:** Mittel

---

### 5. Live-Vorschau der Kalkulation ⭐⭐⭐⭐
**Aktuell:** Änderungen wirken sich erst nach Speichern
**Ziel:** Sofortige Auswirkungen sehen

**Umsetzung:**
- Reaktive Berechnung bei jeder Eingabe
- KPIs (Marge, Kosten) sofort aktualisieren
- Warnungen sofort anzeigen (z.B. Marge unter Ziel)
- Debounce für Performance (z.B. 500ms)

**Difficulty:** Mittel
**Impact:** Hoch

---

### 6. Benachrichtigungen bei Änderungen ⭐⭐⭐
**Aktuell:** Keine Info wenn andere Benutzer ändern
**Ziel:** Informiert werden bei Konflikten

**Umsetzung:**
- Supabase Realtime Subscription nutzen
- Toast-Nachricht: "Projekt X wurde von Y geändert"
- Konflikt-Dialog mit Optionen: "Neu laden", "Als Kopie speichern"
- Optional: E-Mail bei wichtigen Änderungen

**Difficulty:** Mittel
**Impact:** Mittel

---

### 7. Export zu Excel (.xlsx) ⭐⭐⭐
**Aktuell:** Nur PDF, CSV, JSON
**Ziel:** Excel mit Formatierung

**Umsetzung:**
- SheetJS Bibliothek nutzen (bereits `xlsx.mini.min.js` vorhanden)
- Formatierung: Fett für Überschriften, Währung formatieren
- Mehrere Sheets: Zusammenfassung, Positionen, Kabel

**Difficulty:** Einfach
**Impact:** Mittel

---

### 8. Code-Struktur verbessern ⭐⭐⭐⭐
**Aktuell:** Alles in einer riesigen index.html (4000+ Zeilen)
**Ziel:** Modularer Code

**Vorgeschlagene Struktur:**
```
index.html          # Nur HTML-Struktur
css/
  ├── styles.css    # Alle Styles
  └── print.css     # Druck-Styles
js/
  ├── config.js     # Konfiguration
  ├── app.js        # Haupt-Logik
  ├── calc.js       # Kalkulations-Logik
  ├── supabase.js   # Datenbank-Funktionen
  └── ui.js         # UI-Rendering
```

**Vorteile:**
- Besser lesbar
- Easier zu debuggen
- TypeScript-Upgrade möglich
- Wartbarkeit

**Difficulty:** Hoch
**Impact:** Hoch (langfristig)

---

### 9. TypeScript statt JavaScript ⭐⭐⭐
**Aktuell:** Reines JavaScript
**Ziel:** Typsicherheit

**Umsetzung:**
- Alle .js Dateien zu .ts umbenennen
- Typen definieren für alle Datenstrukturen
- TypeScript-Compiler in Build-Prozess integrieren

**Vorteile:**
- Fehler zur Compile-Zeit
- Bessere IDE-Unterstützung
- Refactoring sicherer

**Difficulty:** Hoch
**Impact:** Hoch (langfristig)

---

### 10. Duplicate Detection ⭐⭐
**Aktuell:** Keine Erkennung ähnlicher Projekte
**Ziel:** Warnung bei ähnlichen Projekten

**Umsetzung:**
- Bei neuem Projekt: Prüfen ob ähnliche Projekte existieren
- Kriterien: Gleiche Adresse, ähnliche Größe, gleicher Kunde
- Hinweis: "Ähnliches Projekt existiert: Projekt X (von Datum Y)"

**Difficulty:** Mittel
**Impact:** Mittel

---

### 11. AI-Unterstützung (ChatGPT Integration) ⭐⭐⭐
**Aktuell:** Keine AI-Hilfe
**Ziel:** Optionale AI-Unterstützung

**Mögliche Features:**
- [ ] "Schlage Module für 10kWp vor"
- [ ] "Optimiere Marge"
- [ ] "Fehlende Preise vorschlagen"
- [ ] "Erklärung für Kunden generieren"

**Umsetzung:**
- OpenAI API Integration in Supabase Edge Function
- Button "AI-Hilfe" in UI
- Antworten als Vorschläge (nicht automatisch übernehmen)

**Difficulty:** Hoch
**Impact:** Mittel (optional)

---

### 12. Bessere Mobile-Ansicht ⭐⭐⭐
**Aktuell:** Responsive aber umständlich auf Mobil
**Ziel:** Bessere Mobile-UX

**Umsetzung:**
- Touch-freundlichere Buttons
- Weniger Scrollen auf Mobil
- Wichtige Aktionen immer sichtbar
- Mobile-natives Menü (Hamburger)

**Difficulty:** Mittel
**Impact:** Mittel

---

### 13. Unit Tests ⭐⭐⭐⭐
**Aktuell:** Keine Tests
**Ziel:** Tests für kritische Logik

**Zu testende Funktionen:**
- Geo-Berechnungen (Dach, Schienen, etc.)
- Preisberechnungen
- Marge-Berechnungen
- Konvertierungsfunktionen

**Umsetzung:**
- Jest oder Vitest für Tests
- Test-Ordner: `tests/`
- CI/CD Integration

**Difficulty:** Mittel
**Impact:** Hoch (Qualität)

---

### 14. Environment-Variablen statt config.js ⭐⭐⭐⭐
**Aktuell:** config.js im Repo (Sicherheitsrisiko)
**Ziel:** .env Datei / Secrets

**Umsetzung:**
- config.js aus .gitignore entfernen
- config.example.js als Template
- GitHub Actions Secrets für Deployments
- Lokale .env Datei

**Difficulty:** Einfach
**Impact:** Hoch (Sicherheit)

---

### 15. Automatische Backups ⭐⭐⭐
**Aktuell:** Supabase Free hat keine täglichen Backups
**Ziel:** Automatische Backups

**Umsetzung:**
- Supabase CLI für lokale Backups
- Cron-Job für tägliche Backups
- Backups auf externem Speicher (z.B. S3)

**Difficulty:** Mittel
**Impact:** Hoch (Datensicherheit)

---

### 16. Benutzerhandbuch ⭐⭐
**Aktuell:** Nur README für Admins
**Ziel:** Handbuch für Endnutzer

**Inhalt:**
- Erste Schritte
- Projekt anlegen
- Positionen hinzufügen
- Kabel erfassen
- Export/Druck
- FAQ

**Umsetzung:**
- docs/user-guide.md
- Button "?" in UI mit Link

**Difficulty:** Einfach
**Impact:** Mittel

---

### 17. API-Dokumentation ⭐⭐
**Aktuell:** Keine Dokumentation der Supabase-Funktionen
**Ziel:** API-Docs

**Umsetzung:**
- docs/api.md
- Beschreibung aller Supabase-Funktionen
- Beispiele für Aufrufe

**Difficulty:** Einfach
**Impact:** Mittel

---

### 18. Rate Limiting Handling ⭐⭐
**Aktuell:** Keine spezifische Fehlerbehandlung
**Ziel:** Bessere Fehlerbehandlung bei Rate Limits

**Umsetzung:**
- Retry-Logic bei Rate Limits
- Anzeige: "Zu viele Anfragen, bitte warten..."
- Exponential Backoff

**Difficulty:** Einfach
**Impact:** Mittel

---

### 19. Datenbank-Indizes optimieren ⭐⭐
**Aktuell:** Grundlegende Indizes
**Ziel:** Performance bei vielen Projekten

**Umsetzung:**
- Indizes für häufige Queries analysieren
- Composite Indizes für Filter-Kombinationen
- Performance-Tests mit 1000+ Projekten

**Difficulty:** Mittel
**Impact:** Hoch (bei vielen Projekten)

---

### 20. E2E Tests ⭐⭐⭐
**Aktuell:** Keine End-to-End Tests
**Ziel:** Kritische Workflows testen

**Zu testende Workflows:**
- Login
- Projekt anlegen
- Speichern
- Konflikt-Erkennung
- Export

**Umsetzung:**
- Playwright oder Cypress
- tests/e2e/
- CI/CD Integration

**Difficulty:** Mittel
**Impact:** Hoch (Qualität)

---

## 📋 Empfohlene Reihenfolge der Umsetzung

### Phase 1 (Schnelle Wins - 1-2 Wochen)
1. Dashboard mit Schnellaktionen
2. Bessere Filter und Suche
3. Export zu Excel
4. Environment-Variablen
5. Benutzerhandbuch

### Phase 2 (Mittel - 2-4 Wochen)
6. Projekt-Vorlagen
7. Live-Vorschau
8. Benachrichtigungen
9. Mobile-UX verbessern
10. Duplicate Detection

### Phase 3 (Langfristig - 1-3 Monate)
11. Code-Struktur verbessern
12. TypeScript
13. Unit Tests
14. E2E Tests
15. Automatische Backups

### Phase 4 (Optional)
16. AI-Unterstützung
17. Projekt-Tags
18. API-Dokumentation
19. Rate Limiting
20. Datenbank-Indizes

---

## 🤖 Für ChatGPT/Claude

Kopiere diesen gesamten Text in ChatGPT oder Claude mit folgendem Prompt:

```
Ich habe ein PV-Kalkulationstool in JavaScript mit Supabase. Bitte hilf mir bei der Umsetzung der Verbesserungsvorschläge in der Datei. Ich möchte mit Phase 1 beginnen. Welcher Punkt soll ich zuerst angehen und wie gehst du vor?
```

---

## 📞 Kontakt bei Fragen

Bei Fragen zur Umsetzung oder Priorisierung, erstelle ein Issue im GitHub Repository oder kontaktiere den Entwickler.
