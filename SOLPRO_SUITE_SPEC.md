# SOLPRO SUITE - COMPREHENSIVE FEATURE SPECIFICATION

**Projekt:** SOLPRO Suite (PV-Kalkulation + Messtool + Admin Management)
**Agent:** ChatGPT Astra 6.3 (Ultra Mode)
**Hosting:** GitHub Pages + Supabase
**Integration:** MCP/API Verknüpfung verfügbar
**Stand:** 14.12.2026
**Vision:** World-Class ERP für PV-Branche

---

## 🎯 MISSION STATEMENT

Baue eine **integrierte SOLPRO Suite**, die **PV-Kalkulation**, **Messtool** und **Admin Management** nahtlos vereint. Das System muss **world-class** aussehen und **ultra-schnell** funktionieren. Alle Features müssen **DSGVO-konform** sein (keine Kunden-Daten in der Kalkulation).

**Kernprinzipien:**
- ✨ **Flawless 60fps** animations everywhere
- 🎭 **Glassmorphism** mit elevated shadows und depth
- 🌈 **Dynamic theming** (perfect light/dark mode)
- ⚡ **Instant feedback** für jede User-Action
- 🧠 **Contextual intelligence** (smart defaults, predictive UI)
- 📱 **Mobile-first** but desktop-optimized
- ♿ **WCAG 2.1 AA** accessibility standard
- 🔒 **DSGVO-konform** - keine sensiblen Kundendaten
- 👥 **Flexible Rollen** - Admin definiert eigene Rollen

---

## 🏗️ ARCHITECTURE OVERVIEW

### System Components
```
SOLPRO Suite
├── PV-Kalkulation Tool (Frontend)
├── Messtool (Frontend)
├── Admin Management (Frontend)
├── Supabase Backend
│   ├── Authentication & Authorization
│   ├── Database (PostgreSQL)
│   ├── Edge Functions
│   └── Storage
└── Shared Design System
```

### Data Flow
```
User → Frontend (GitHub Pages) → Supabase API → Database
                              ↓
                         Local Storage (offline)
                              ↓
                         Sync when online
```

---

## 🔐 AUTHENTICATION & AUTHORIZATION

### User Roles System

#### Predefined Roles
1. **admin** - Voller Zugriff auf alles
2. **kalkulation** - PV-Kalkulation erstellen/bearbeiten
3. **messtechnik** - Messtool verwenden
4. **lesen** - Nur Lesezugriff
5. **wartet** - Kein Zugriff bis Freigabe
6. **gesperrt** - Kein Zugriff

#### Custom Roles (Admin-definiert)
Admin kann eigene Rollen erstellen mit:
- **Name:** z.B. "Vertriebsleiter", "Projektleiter", "Buchhalter"
- **Berechtigungen:** Checkboxes für einzelne Features
- **Farbe:** Visuelle Unterscheidung
- **Beschreibung:** Was die Rolle darf

**Beispiel Custom Roles:**
```
- "Vertriebsleiter": Kann Angebote erstellen, aber nicht kalkulieren
- "Projektleiter": Kann Projekte zuweisen, aber nicht bearbeiten
- "Buchhalter": Kann nur Finanzdaten sehen
- "Service-Techniker": Nur Messtool-Zugriff
```

### Permission Matrix
```javascript
{
  // PV-Kalkulation
  'pv.view': boolean,
  'pv.create': boolean,
  'pv.edit': boolean,
  'pv.delete': boolean,
  'pv.export': boolean,
  
  // Messtool
  'messtool.view': boolean,
  'messtool.create': boolean,
  'messtool.edit': boolean,
  'messtool.delete': boolean,
  'messtool.sign': boolean,
  
  // Admin Management
  'admin.users': boolean,
  'admin.roles': boolean,
  'admin.templates': boolean,
  'admin.prices': boolean,
  'admin.stuecklisten': boolean,
  'admin.reports': boolean,
  'admin.settings': boolean,
  
  // Shared
  'shared.view': boolean,
  'shared.export': boolean,
  'shared.import': boolean
}
```

### Authentication Flow
1. User meldet sich an (E-Mail/Passwort)
2. System prüft Rolle und Berechtigungen
3. User wird zum passenden Bereich weitergeleitet
4. Session wird in Supabase Auth verwaltet
5. Token-Aktualisierung automatisch

---

## 📊 PV-KALKULATION TOOL

### Core Features

#### 1. Drei Kalkulations-Modi
- **Leichte Kalk** - Schnell für Standardprojekte
- **Detail** - Für komplexe Anlagen >100kWp
- **Nachkalk** - Ist-Kosten vs. Soll-Kosten

#### 2. Umfassende Positionserfassung
- Module, UK/DC-Montage, Wechselrichter
- Speicher, Ladeinfrastruktur
- Kabel & Leitungen (Einzelerfassung)
- AC-Montage, Baustelle, Konditionen

#### 3. Geo-Berechnungen
- Automatische Berechnung von:
  - Schienen, Dachhaken, Klemmen
  - Ballast für Flachdächer
  - Windleitbleche
  - Trapez-Dach-Befestigungen

#### 4. Erfahrungswerte-System
- Zentrale EK-Preise, Stunden
- Versionsverwaltung
- Admin-only Bearbeitung

#### 5. Projekt-Verlauf
- Jede Änderung als Version
- Wiederherstellung möglich
- Wer hat was geändert

#### 6. Konflikt-Erkennung
- "Jemand anderes hat geändert"
- Neu laden oder als Kopie

#### 7. Import-Funktionen
- PDF (Angebote)
- Excel (TAIFUN, SL-Rack)
- CSV
- JSON

#### 8. Reports-Generator (NEU)
- **Angebot** (PDF)
- **Kunden-Präsentation** (PDF)
- **Materialliste** (Excel/PDF)
- **Stundenplan** (Excel)
- **Technische Dokumentation** (PDF)

#### 9. Kalkulations-Vorlagen (NEU)
- **Vorkalk-Templates:** 10kWp, 20kWp, 50kWp
- **Nachkalk-Templates:** Standard-Nachkalk
- **peter.at-Templates:** peter.at Standard
- **Custom-Templates:** User-created

#### 10. Live-Vorschau (NEU)
- Reaktive Berechnung bei jeder Eingabe
- KPIs sofort aktualisieren
- Warnungen sofort anzeigen

---

## 📏 MESSTOOL

### Core Features

#### 1. Messwert-Erfassung
- DC-Messungen (Spannung, Strom, Leistung)
- AC-Messungen (Spannung, Strom, Leistung)
- Isolationswiderstand
- Erdungswiderstand
- Funktionsprüfung

#### 2. Bereichs-System
- **Bereich wählen** nach Login
- Bereichs-spezifische Daten
- Bereichs-Admin-Verwaltung

#### 3. Projekt-Zuweisung
- Elektriker und Bauleitung zuweisen
- Projekt-spezifische Rechte
- PPK (Prüfprotokoll) für Elektriker

#### 4. Versionsverwaltung
- Automatische Versionierung
- Wiederherstellung möglich
- Wer hat was geändert

#### 5. Digitale Signatur
- Unterschrift für Messprotokoll
- Automatische Sperrung nach Signatur
- Admin kann entsperren

#### 6. Import-Funktionen
- **PVSOL JSON** - Wechselrichter-Konfiguration
- **Excel/CSV** - Messwerte
- **PDF** - Externe Messprotokolle

#### 7. Berichte
- Messprotokoll (PDF)
- Prüfbericht (PDF)
- Export als Excel

#### 8. Offline-Modus
- Lokale Speicherung
- Sync wenn online
- Konflikt-Erkennung

---

## 👥 ADMIN MANAGEMENT (NUR ADMIN)

### 1. Benutzerverwaltung
- **Benutzer anlegen** (E-Mail, Passwort, Rolle)
- **Rollen zuweisen** (vordefiniert oder custom)
- **Benutzer deaktivieren** (gesperrt)
- **Passwort zurücksetzen**
- **Benutzer-Historie**

### 2. Custom Rollen-Management
- **Rollen erstellen** (Name, Beschreibung, Farbe)
- **Berechtigungen definieren** (Checkbox-Matrix)
- **Rollen zuweisen** an Benutzer
- **Rollen löschen** (wenn nicht verwendet)

**Beispiel UI:**
```
┌─────────────────────────────────────────┐
│ Rollen-Verwaltung                        │
├─────────────────────────────────────────┤
│ [+ Neue Rolle]                           │
│                                          │
│ Vordefinierte Rollen:                    │
│ ├── admin (Alle Berechtigungen)          │
│ ├── kalkulation (PV-Kalk)                │
│ ├── messtechnik (Messtool)               │
│ ├── lesen (Nur Lesezugriff)              │
│                                          │
│ Custom Rollen:                           │
│ ├── Vertriebsleiter (Angebote)           │
│ ├── Projektleiter (Zuweisung)            │
│ ├── Buchhalter (Finanzen)                │
│ └── Service-Techniker (Messtool)         │
└─────────────────────────────────────────┘
```

### 3. Stücklisten-Management (NUR ADMIN)
- **Stücklisten pro Projekt** hochladen
- **Batch-Upload** (mehrere Dateien gleichzeitig)
- **Formate:** Excel, CSV, PDF, JSON
- **Zuordnung:** Projekt → Stückliste
- **Versionierung:** Stücklisten-Änderungen tracken

**Features:**
- Upload-Interface mit Drag & Drop
- Fortschrittsanzeige
- Fehler-Handling
- Vorschau vor Import
- automatische Zuordnung zu Projekten

### 4. Preislisten-Management (NUR ADMIN)
- **Preislisten von Partnern importieren**
  - eFabrik
  - Weitere Partner
- **Preis-Management**
  - Preise festlegen
  - Preise aktualisieren
  - Preise archivieren
- **Preis-Historie**
  - Wann wurde Preis geändert
  - Wer hat Preis geändert
  - Alter vs. neuer Preis

**Beispiel UI:**
```
┌─────────────────────────────────────────┐
│ Preislisten-Verwaltung                   │
├─────────────────────────────────────────┤
│ [+ Neue Preisliste]                      │
│                                          │
│ Partner:                                 │
│ ├── eFabrik (Aktiv)                     │
│ ├── Partner B (Inaktiv)                 │
│ └── Partner C (Inaktiv)                 │
│                                          │
│ Letzte Updates:                          │
│ ├── eFabrik - 14.12.2026 (500 Produkte) │
│ ├── Partner B - 01.12.2026 (300 Produkte)│
│ └── Partner C - 15.11.2026 (200 Produkte)│
└─────────────────────────────────────────┘
```

### 5. Templates-Management (NUR ADMIN)
- **Kalkulations-Vorlagen** erstellen/bearbeiten
- **Messtool-Vorlagen** erstellen/bearbeiten
- **Template-Kategorien** verwalten
- **Template-Nutzung** tracken

### 6. System-Einstellungen (NUR ADMIN)
- **E-Mail-Vorlagen** konfigurieren
- **Benachrichtigungen** einrichten
- **System-Logs** anzeigen
- **Backup-Einstellungen**
- **API-Keys** verwalten

### 7. Berichte & Analytics (NUR ADMIN)
- **Nutzungs-Statistiken**
- **Projekt-Statistiken**
- **Kosten-Analysen**
- **Marge-Analysen**
- **Benutzer-Aktivität**

---

## 🔒 DATENSCHUTZ & DSGVO

### Was NICHT gespeichert wird
- ❌ Kunden-Adressen
- ❌ Kunden-Ansprechpartner
- ❌ Zählpunkt-Nummern
- ❌ Personenbezogene Daten (außer E-Mail für Login)

### Was GESPEICHERT wird
- ✅ Projekt-Daten (kWp, Kosten, Margen)
- ✅ Positionen (Material, Stunden)
- ✅ Messwerte (technische Daten)
- ✅ Benutzer-Daten (E-Mail, Name, Rolle)
- ✅ System-Logs (Aktivitäten)

### Datenschutz-Maßnahmen
- **Row Level Security** auf allen Tabellen
- **Verschlüsselung** in Transit und at Rest
- **Zugriffs-Logs** für alle Änderungen
- **Daten-Minimierung** (nur notwendige Daten)
- **Recht auf Löschung** (Admin kann Benutzer löschen)

---

## 🎨 DESIGN SYSTEM

### Color Palette
```css
/* Light Mode */
--bg-primary: #F8F9FA;
--bg-secondary: #FFFFFF;
--brand-primary: #A9C436; /* SOLPRO Green */
--text-primary: #1A1D21;
--text-secondary: #6B7280;

/* Dark Mode */
--bg-primary: #0F1117;
--bg-secondary: #1A1D27;
--brand-primary: #A9C436;
--text-primary: #F3F4F6;
--text-secondary: #9CA3AF;
```

### Typography
```css
--font-sans: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
--font-mono: 'JetBrains Mono', 'Fira Code', Consolas, monospace;

/* Type Scale */
--text-xs: 0.75rem;
--text-sm: 0.875rem;
--text-base: 1rem;
--text-lg: 1.125rem;
--text-xl: 1.25rem;
--text-2xl: 1.5rem;
--text-3xl: 1.875rem;
--text-4xl: 2.25rem;
```

### Components
- **Glassmorphism Cards** - Elevated surfaces
- **Quick Action Buttons** - Gradient on hover
- **Project Cards** - Marge color coding
- **Stats Cards** - Animated counters
- **Tables** - Sortable, filterable
- **Modals** - Smooth transitions
- **Toasts** - Success/error notifications

---

## 🚀 IMPLEMENTATION PRIORITY

### Phase 1: Foundation (Week 1-2)
1. **Design System** - Colors, typography, spacing
2. **Authentication** - Login, roles, permissions
3. **Layout Structure** - Sidebar, top bar, main content
4. **Dashboard** - Welcome screen with quick actions

### Phase 2: PV-Kalkulation (Week 3-4)
5. **PV-Kalkulation Core** - Modes, positions, calculations
6. **Reports-Generator** - PDF, Excel exports
7. **Templates** - Template system
8. **Live-Vorschau** - Real-time calculations

### Phase 3: Messtool (Week 5-6)
9. **Messtool Core** - Measurement entry, calculations
10. **Bereichs-System** - Area management
11. **Signaturen** - Digital signatures
12. **Offline-Modus** - Local storage, sync

### Phase 4: Admin Management (Week 7-8)
13. **Benutzerverwaltung** - User management
14. **Custom Rollen** - Role definition
15. **Stücklisten-Management** - Upload, batch processing
16. **Preislisten-Management** - Partner imports, price management

### Phase 5: Polish (Week 9-10)
17. **Advanced Filters** - Search, filtering
18. **Animations** - Micro-interactions
19. **Mobile Optimization** - Responsive design
20. **Accessibility** - WCAG compliance
21. **Performance** - Optimization

---

## 📊 SUCCESS CRITERIA

### Design Excellence
- [ ] Design looks **brutal gut** - premium, polished, world-class
- [ ] All animations are **smooth 60fps**
- [ ] Dark/light mode is **perfect**
- [ ] Mobile experience is **flawless**
- [ ] Accessibility is **WCAG 2.1 AA** compliant

### Functionality
- [ ] PV-Kalkulation works **perfectly**
- [ ] Messtool works **perfectly**
- [ ] Admin Management is **intuitive**
- [ ] Custom roles work **correctly**
- [ ] Stücklisten upload works **reliably**
- [ ] Preislisten import works **accurately**

### Performance
- [ ] FCP < 1.0s
- [ ] LCP < 2.5s
- [ ] TTI < 3.5s
- [ ] Bundle size < 500KB
- [ ] No layout shifts

### Security & Privacy
- [ ] DSGVO-konform (keine Kunden-Daten)
- [ ] Row Level Security aktiv
- [ ] Alle Änderungen geloggt
- [ ] Berechtigungen funktionieren korrekt

---

## 🎯 FINAL INSTRUCTION

**BUILD THE BEST SOLPRO SUITE IN THE WORLD.**

This is not just a tool - it's a **complete ERP system** for the PV industry. Every pixel, every animation, every interaction should be **perfect**.

**Remember:**
- 🎨 Design is not decoration - it's **communication**
- ⚡ Speed is not optional - it's **expected**
- ♿ Accessibility is not a feature - it's a **requirement**
- 🔒 Privacy is not optional - it's **law**
- 🚀 Excellence is not a goal - it's the **standard**

**NOW BUILD SOMETHING INCREDIBLE.** 🔥
