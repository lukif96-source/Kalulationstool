# SOLPRO SUITE - COMPREHENSIVE FEATURE SPECIFICATION
## World-Class ERP für PV-Branche

**Projekt:** SOLPRO Suite (PV-Kalkulation + Messtool + Admin Management)
**Agent:** ChatGPT Astra 6.3 (Ultra Mode)
**Hosting:** GitHub Pages + Supabase
**Integration:** MCP/API Verknüpfung verfügbar
**Stand:** 14.12.2026
**Vision:** World-Class ERP für PV-Branche
**Design Philosophy:** Unified, Premium, Brutal Gut
**Developer Notes:** Senior Software-Engineer Perspective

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
- 🎨 **Unified Design** - Beide Tools sehen identisch aus

---

## 🧠 DEVELOPER INSIGHTS & RECOMMENDATIONS

### Meine Erfahrungen als Senior Software-Engineer:

#### 1. **State Management ist KRITISCH**
**Problem:** Bei komplexen Tools wird State-Management schnell unübersichtlich.
**Lösung:** 
```javascript
// Empfohlen: Simple State Object
const AppState = {
  user: null,
  role: null,
  permissions: {},
  currentView: 'dashboard',
  projects: [],
  messtool: {},
  admin: {},
  ui: {
    theme: 'auto',
    sidebarOpen: true,
    modal: null,
    toast: null
  }
};

// Reactive Updates
function updateState(path, value) {
  // Deep update with reactivity
}
```

#### 2. **Performance: Lazy Loading ist Pflicht**
**Problem:** Große Dateien verlangsamen Initial Load.
**Lösung:**
```javascript
// Lazy load modules
const PVKalk = () => import('./modules/pv-kalk.js');
const Messtool = () => import('./modules/messtool.js');
const Admin = () => import('./modules/admin.js');

// Load on demand
async function loadModule(moduleName) {
  const module = await import(`./modules/${moduleName}.js`);
  return module.default;
}
```

#### 3. **Error Handling: Global Error Boundary**
**Problem:** Fehler in einem Modul können alles kaputt machen.
**Lösung:**
```javascript
// Global error handler
window.addEventListener('error', (event) => {
  console.error('Global Error:', event.error);
  showErrorToast('Ein Fehler ist aufgetreten. Bitte Seite neu laden.');
});

// Module-level error boundaries
class ModuleErrorBoundary {
  constructor(moduleName) {
    this.moduleName = moduleName;
  }
  
  async load() {
    try {
      return await import(`./modules/${this.moduleName}.js`);
    } catch (error) {
      console.error(`Failed to load ${this.moduleName}:`, error);
      return this.getFallbackModule();
    }
  }
}
```

#### 4. **Supabase: Realtime ist powerful aber tricky**
**Problem:** Realtime-Subscriptions können performance-mäßig teuer sein.
**Lösung:**
```javascript
// Smart Realtime - only subscribe when needed
class RealtimeManager {
  constructor() {
    this.subscriptions = new Map();
  }
  
  subscribe(channel, callback) {
    if (this.subscriptions.has(channel)) {
      return; // Already subscribed
    }
    
    const subscription = supabase
      .channel(channel)
      .on('postgres_changes', { event: '*', schema: 'public' }, callback)
      .subscribe();
    
    this.subscriptions.set(channel, subscription);
  }
  
  unsubscribe(channel) {
    const subscription = this.subscriptions.get(channel);
    if (subscription) {
      subscription.unsubscribe();
      this.subscriptions.delete(channel);
    }
  }
}
```

#### 5. **Caching Strategy: Intelligent**
**Problem:** Zu viel Caching = stale data, zu wenig = slow.
**Lösung:**
```javascript
// Cache with TTL
class CacheManager {
  constructor() {
    this.cache = new Map();
    this.ttl = 5 * 60 * 1000; // 5 minutes
  }
  
  set(key, value, ttl = this.ttl) {
    this.cache.set(key, {
      value,
      expiry: Date.now() + ttl
    });
  }
  
  get(key) {
    const item = this.cache.get(key);
    if (!item) return null;
    
    if (Date.now() > item.expiry) {
      this.cache.delete(key);
      return null;
    }
    
    return item.value;
  }
  
  invalidate(key) {
    this.cache.delete(key);
  }
}
```

#### 6. **Form Validation: Client + Server**
**Problem:** Nur Client-Validation ist unsicher, nur Server-Validation ist langsam.
**Lösung:**
```javascript
// Client-side validation (UX)
function validateProject(data) {
  const errors = {};
  
  if (!data.name || data.name.length < 3) {
    errors.name = 'Name muss mindestens 3 Zeichen haben';
  }
  
  if (!data.kwp || data.kwp <= 0) {
    errors.kwp = 'kWp muss größer als 0 sein';
  }
  
  return errors;
}

// Server-side validation (Security)
// In Supabase Edge Function
async function validateProjectServer(data) {
  // Additional server-side checks
  // Rate limiting
  // Business logic validation
}
```

#### 7. **Offline Support: Smart Sync**
**Problem:** Offline-Nutzung ist komplex, aber wichtig.
**Lösung:**
```javascript
// Offline-first approach
class OfflineManager {
  constructor() {
    this.queue = [];
    this.isOnline = navigator.onLine;
  }
  
  async save(data) {
    if (this.isOnline) {
      return await this.saveToServer(data);
    } else {
      this.queue.push(data);
      return this.saveToLocal(data);
    }
  }
  
  async sync() {
    if (!this.isOnline) return;
    
    for (const item of this.queue) {
      try {
        await this.saveToServer(item);
        this.queue.shift();
      } catch (error) {
        console.error('Sync failed:', error);
        break; // Stop on first error
      }
    }
  }
}
```

---

## 🏗️ ARCHITECTURE OVERVIEW

### System Components
```
SOLPRO Suite
├── PV-Kalkulation Tool (Frontend)
├── Messtool (Frontend - VEREINFACHT)
├── Admin Management (Frontend)
├── Supabase Backend
│   ├── Authentication & Authorization
│   ├── Database (PostgreSQL)
│   ├── Edge Functions
│   └── Storage
└── Shared Design System (UNIFIED)
```

### Data Flow
```
User → Frontend (GitHub Pages) → Supabase API → Database
                              ↓
                         Local Storage (offline)
                              ↓
                         Sync when online
```

### Design Unity
- **Gleiche Farbpalette** für beide Tools
- **Gleiche Typografie** für beide Tools
- **Gleiche Komponenten** (Cards, Buttons, Modals)
- **Gleiche Animationen** (Transitions, Micro-interactions)
- **Gleiche Navigation** (Sidebar, Top Bar)
- **Gleiche Auth** (Login, Rollen, Berechtigungen)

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
- "Elektro-Meister": Messtool + eingeschränkte Kalkulation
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
  
  // Messtool (VEREINFACHT)
  'messtool.view': boolean,
  'messtool.create': boolean,
  'messtool.edit': boolean,
  'messtool.delete': boolean,
  'messtool.export': boolean,
  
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
6. **Single Sign-On** für beide Tools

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

## 📏 MESSTOOL (VEREINFACHT)

### Core Features (NUR 3 FEATURES)

#### 1. Messblatt
- **Messwert-Erfassung**
  - DC-Messungen (Spannung, Strom, Leistung)
  - AC-Messungen (Spannung, Strom, Leistung)
  - Isolationswiderstand
  - Erdungswiderstand
  - Funktionsprüfung
  
- **Messblatt-Layout**
  - Übersichtliche Tabelle
  - Kategorien (DC, AC, Schutz)
  - Status-Anzeige (OK, Fehler, Offene Punkte)
  - Export als PDF/Excel

#### 2. Wocheneinteilung
- **Wochen-Planung**
  - Kalenderansicht (Woche/Monat)
  - Termin-Planung
  - Mitarbeiter-Zuweisung
  - Status-Tracking (Geplant, In Arbeit, Abgeschlossen)
  
- **Features**
  - Drag & Drop für Termine
  - Farb-Codierung nach Status
  - Erinnerungen
  - Sync mit Google Calendar (optional)

#### 3. Leitungsberechnung
- **Leitungslängen-Berechnung**
  - Automatische Berechnung basierend auf:
    - Modul-Anzahl
    - Dach-Größe
    - Wechselrichter-Position
    - Leitungswege
  
- **Berechnungstypen**
  - DC-Leitungen (String, Modul zu WR)
  - AC-Leitungen (WR zu Verteiler)
  - Kommunikationsleitungen (CAT6, etc.)
  
- **Output**
  - Materialliste (Kabeltypen, Längen)
  - Kosten-Berechnung
  - Installations-Hinweise

### Was NICHT enthalten ist
- ❌ PPK (Prüfprotokoll)
- ❌ Anlagenbuch
- ❌ Signaturen
- ❌ Bereichs-System
- ❌ Offline-Modus
- ❌ Versionsverwaltung
- ❌ Import-Funktionen (außer Messblatt-Export)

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

## 🎨 DESIGN SYSTEM (UNIFIED)

### Color Palette

#### Light Mode
```css
:root[data-theme="light"] {
  /* Backgrounds */
  --bg-primary: #F8F9FA;
  --bg-secondary: #FFFFFF;
  --bg-tertiary: #F1F3F5;
  
  /* Surfaces */
  --surface-glass: rgba(255, 255, 255, 0.7);
  --surface-elevated: rgba(255, 255, 255, 0.85);
  --surface-overlay: rgba(0, 0, 0, 0.05);
  
  /* Borders */
  --border-subtle: rgba(0, 0, 0, 0.08);
  --border-medium: rgba(0, 0, 0, 0.12);
  --border-strong: rgba(0, 0, 0, 0.2);
  
  /* Text */
  --text-primary: #1A1D21;
  --text-secondary: #6B7280;
  --text-tertiary: #9CA3AF;
  --text-inverse: #FFFFFF;
  
  /* Brand Colors */
  --brand-primary: #A9C436; /* SOLPRO Green */
  --brand-primary-hover: #8FA32D;
  --brand-secondary: #6B7280;
  
  /* Semantic Colors */
  --success: #10B981;
  --warning: #F59E0B;
  --error: #EF4444;
  --info: #3B82F6;
  
  /* Shadows */
  --shadow-sm: 0 1px 2px rgba(0, 0, 0, 0.05);
  --shadow-md: 0 4px 6px rgba(0, 0, 0, 0.07), 0 2px 4px rgba(0, 0, 0, 0.06);
  --shadow-lg: 0 10px 15px rgba(0, 0, 0, 0.1), 0 4px 6px rgba(0, 0, 0, 0.05);
  --shadow-xl: 0 20px 25px rgba(0, 0, 0, 0.1), 0 10px 10px rgba(0, 0, 0, 0.04);
  --shadow-glow: 0 0 20px rgba(169, 196, 54, 0.3);
  
  /* Glass Effect */
  --glass-blur: 20px;
  --glass-saturation: 180%;
  --glass-border: 1px solid rgba(255, 255, 255, 0.2);
}
```

#### Dark Mode
```css
:root[data-theme="dark"] {
  /* Backgrounds */
  --bg-primary: #0F1117;
  --bg-secondary: #1A1D27;
  --bg-tertiary: #252836;
  
  /* Surfaces */
  --surface-glass: rgba(26, 29, 39, 0.7);
  --surface-elevated: rgba(37, 40, 54, 0.85);
  --surface-overlay: rgba(255, 255, 255, 0.05);
  
  /* Borders */
  --border-subtle: rgba(255, 255, 255, 0.08);
  --border-medium: rgba(255, 255, 255, 0.12);
  --border-strong: rgba(255, 255, 255, 0.2);
  
  /* Text */
  --text-primary: #F3F4F6;
  --text-secondary: #9CA3AF;
  --text-tertiary: #6B7280;
  --text-inverse: #1A1D21;
  
  /* Brand Colors */
  --brand-primary: #A9C436;
  --brand-primary-hover: #BCD54C;
  --brand-secondary: #9CA3AF;
  
  /* Semantic Colors */
  --success: #34D399;
  --warning: #FBBF24;
  --error: #F87171;
  --info: #60A5FA;
  
  /* Shadows */
  --shadow-sm: 0 1px 2px rgba(0, 0, 0, 0.3);
  --shadow-md: 0 4px 6px rgba(0, 0, 0, 0.4), 0 2px 4px rgba(0, 0, 0, 0.3);
  --shadow-lg: 0 10px 15px rgba(0, 0, 0, 0.5), 0 4px 6px rgba(0, 0, 0, 0.3);
  --shadow-xl: 0 20px 25px rgba(0, 0, 0, 0.6), 0 10px 10px rgba(0, 0, 0, 0.4);
  --shadow-glow: 0 0 20px rgba(169, 196, 54, 0.4);
  
  /* Glass Effect */
  --glass-blur: 20px;
  --glass-saturation: 180%;
  --glass-border: 1px solid rgba(255, 255, 255, 0.1);
}
```

### Typography

#### Font Stack
```css
:root {
  --font-sans: 'Inter', -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif;
  --font-mono: 'JetBrains Mono', 'Fira Code', Consolas, monospace;
}
```

#### Type Scale
```css
--text-xs: 0.75rem;    /* 12px */
--text-sm: 0.875rem;   /* 14px */
--text-base: 1rem;     /* 16px */
--text-lg: 1.125rem;   /* 18px */
--text-xl: 1.25rem;    /* 20px */
--text-2xl: 1.5rem;    /* 24px */
--text-3xl: 1.875rem;  /* 30px */
--text-4xl: 2.25rem;   /* 36px */
--text-5xl: 3rem;      /* 48px */
--text-6xl: 3.75rem;   /* 60px */

/* Line Heights */
--leading-tight: 1.25;
--leading-snug: 1.375;
--leading-normal: 1.5;
--leading-relaxed: 1.625;
--leading-loose: 2;

/* Font Weights */
--font-normal: 400;
--font-medium: 500;
--font-semibold: 600;
--font-bold: 700;
```

### Spacing System
```css
--space-0: 0;
--space-1: 0.25rem;   /* 4px */
--space-2: 0.5rem;    /* 8px */
--space-3: 0.75rem;   /* 12px */
--space-4: 1rem;      /* 16px */
--space-5: 1.25rem;   /* 20px */
--space-6: 1.5rem;    /* 24px */
--space-8: 2rem;      /* 32px */
--space-10: 2.5rem;   /* 40px */
--space-12: 3rem;     /* 48px */
--space-16: 4rem;     /* 64px */
--space-20: 5rem;     /* 80px */
--space-24: 6rem;     /* 96px */
```

### Border Radius
```css
--radius-sm: 0.375rem;   /* 6px */
--radius-md: 0.5rem;     /* 8px */
--radius-lg: 0.75rem;    /* 12px */
--radius-xl: 1rem;       /* 16px */
--radius-2xl: 1.5rem;    /* 24px */
--radius-3xl: 2rem;      /* 32px */
--radius-full: 9999px;
```

### Animation & Transitions
```css
/* Easing Functions */
--ease-in-out: cubic-bezier(0.4, 0, 0.2, 1);
--ease-out: cubic-bezier(0, 0, 0.2, 1);
--ease-in: cubic-bezier(0.4, 0, 1, 1);
--ease-spring: cubic-bezier(0.34, 1.56, 0.64, 1);

/* Durations */
--duration-fast: 150ms;
--duration-normal: 300ms;
--duration-slow: 500ms;
--duration-slower: 700ms;

/* Specific Animations */
--transition-all: all var(--duration-normal) var(--ease-in-out);
--transition-colors: color, background-color, border-color var(--duration-normal) var(--ease-in-out);
--transition-transform: transform var(--duration-normal) var(--ease-out);
--transition-opacity: opacity var(--duration-normal) var(--ease-in-out);
```

### Components

#### Cards (Glassmorphism)
```css
.glass-card {
  background: var(--surface-glass);
  backdrop-filter: blur(var(--glass-blur)) saturate(var(--glass-saturation));
  border: var(--glass-border);
  border-radius: var(--radius-2xl);
  box-shadow: var(--shadow-lg);
  padding: var(--space-6);
  transition: var(--transition-all);
}

.glass-card:hover {
  transform: translateY(-2px);
  box-shadow: var(--shadow-xl);
  border-color: var(--border-medium);
}
```

#### Buttons
```css
.btn-primary {
  background: linear-gradient(135deg, var(--brand-primary), var(--brand-primary-hover));
  color: var(--text-inverse);
  border: none;
  border-radius: var(--radius-full);
  padding: var(--space-3) var(--space-6);
  font-weight: var(--font-semibold);
  cursor: pointer;
  transition: var(--transition-all);
  box-shadow: var(--shadow-md);
}

.btn-primary:hover {
  transform: translateY(-1px);
  box-shadow: var(--shadow-lg), var(--shadow-glow);
}

.btn-primary:active {
  transform: translateY(0);
  box-shadow: var(--shadow-sm);
}
```

#### Quick Action Buttons
```css
.quick-action {
  display: flex;
  align-items: center;
  gap: var(--space-4);
  padding: var(--space-5);
  background: var(--surface-glass);
  backdrop-filter: blur(var(--glass-blur));
  border: var(--glass-border);
  border-radius: var(--radius-xl);
  cursor: pointer;
  transition: var(--transition-all);
  position: relative;
  overflow: hidden;
}

.quick-action::before {
  content: '';
  position: absolute;
  top: 0;
  left: -100%;
  width: 100%;
  height: 100%;
  background: linear-gradient(90deg, transparent, rgba(255,255,255,0.1), transparent);
  transition: left 0.5s;
}

.quick-action:hover::before {
  left: 100%;
}

.quick-action:hover {
  transform: translateY(-2px);
  box-shadow: var(--shadow-lg);
  border-color: var(--brand-primary);
}
```

#### Stats Cards
```css
.stats-card {
  background: var(--surface-glass);
  backdrop-filter: blur(var(--glass-blur));
  border: var(--glass-border);
  border-radius: var(--radius-2xl);
  padding: var(--space-6);
  position: relative;
  overflow: hidden;
}

.stats-card::before {
  content: '';
  position: absolute;
  top: 0;
  left: 0;
  right: 0;
  height: 3px;
  background: var(--card-accent, var(--brand-primary));
}

.stats-value {
  font-size: var(--text-4xl);
  font-weight: var(--font-bold);
  color: var(--text-primary);
  margin: var(--space-2) 0;
}

.stats-trend {
  font-size: var(--text-sm);
  font-weight: var(--font-medium);
}

.stats-trend.positive {
  color: var(--success);
}

.stats-trend.negative {
  color: var(--error);
}
```

#### Project Cards
```css
.project-card {
  background: var(--surface-glass);
  backdrop-filter: blur(var(--glass-blur));
  border: var(--glass-border);
  border-radius: var(--radius-2xl);
  padding: var(--space-6);
  cursor: pointer;
  transition: var(--transition-all);
  position: relative;
}

.project-card:hover {
  transform: translateY(-4px);
  box-shadow: var(--shadow-xl);
  border-color: var(--brand-primary);
}

.project-marge {
  font-weight: var(--font-bold);
  padding: var(--space-1) var(--space-3);
  border-radius: var(--radius-full);
  font-size: var(--text-sm);
}

.project-marge.positive {
  background: rgba(16, 185, 129, 0.1);
  color: var(--success);
}

.project-marge.warning {
  background: rgba(245, 158, 11, 0.1);
  color: var(--warning);
}

.project-marge.negative {
  background: rgba(239, 68, 68, 0.1);
  color: var(--error);
}
```

#### Tables
```css
.data-table {
  width: 100%;
  border-collapse: collapse;
  background: var(--surface-glass);
  backdrop-filter: blur(var(--glass-blur));
  border-radius: var(--radius-xl);
  overflow: hidden;
}

.data-table th {
  background: var(--bg-tertiary);
  padding: var(--space-4);
  text-align: left;
  font-weight: var(--font-semibold);
  color: var(--text-secondary);
  border-bottom: 1px solid var(--border-subtle);
}

.data-table td {
  padding: var(--space-4);
  border-bottom: 1px solid var(--border-subtle);
  color: var(--text-primary);
}

.data-table tr:hover {
  background: var(--surface-overlay);
}
```

### Micro-interactions

#### Loading States
- **Skeleton screens** for all data loading
- **Shimmer effect** on skeletons
- **Progress indicators** for long operations
- **Spinner** for button loading states

#### Hover Effects
- **Lift effect** on cards (translateY -2px)
- **Glow effect** on primary buttons
- **Color shift** on interactive elements
- **Scale effect** on icons (1.05x)

#### Click Effects
- **Ripple effect** on buttons
- **Scale down** on press (0.98x)
- **Success animation** on save
- **Error shake** on validation errors

#### Transitions
- **Page transitions** (fade + slide)
- **Modal transitions** (scale + fade)
- **List item transitions** (staggered fade in)
- **Theme transitions** (smooth color morph)

---

## 📊 DASHBOARD SPECIFICATION

### Layout Structure
```
┌─────────────────────────────────────────────────────────────┐
│  TOP BAR (64px)                                             │
│  [Logo] [Search] [Notifications] [User Menu] [Theme Toggle] │
├─────────────────────────────────────────────────────────────┤
│  SIDEBAR (280px) │  MAIN CONTENT                           │
│                  │                                         │
│  📊 Dashboard    │  ┌───────────────────────────────────┐  │
│  📁 PV-Kalk      │  │ WELCOME BACK                       │  │
│  📏 Messtool     │  │ Good morning, [Name]!              │  │
│  ⚙️ Admin        │  └───────────────────────────────────┘  │
│                  │                                         │
│                  │  ┌──────────────┬──────────────┬──────┐ │
│                  │  │ 📈 Stats 1   │ 📈 Stats 2   │ Stat │ │
│                  │  └──────────────┴──────────────┴──────┘ │
│                  │                                         │
│                  │  ┌───────────────────────────────────┐  │
│                  │  │ ⚡ QUICK ACTIONS                   │  │
│                  │  │ [Vorkalk] [Detail] [Nachkalk]     │  │
│                  │  │ [Messtool] [Admin] [Templates]    │  │
│                  │  └───────────────────────────────────┘  │
│                  │                                         │
│                  │  ┌───────────────────────────────────┐  │
│                  │  │ 📋 RECENT PROJECTS                 │  │
│                  │  │ [Project Card] [Project Card] ...  │  │
│                  │  └───────────────────────────────────┘  │
└─────────────────────────────────────────────────────────────┘
```

### Components Specification

#### 1. Stats Cards
```html
<div class="stats-card" style="--card-accent: var(--brand-primary);">
  <div class="stats-card-header">
    <span class="stats-icon">📊</span>
    <span class="stats-label">Offene Projekte</span>
  </div>
  <div class="stats-value">12</div>
  <div class="stats-trend positive">+2 diese Woche</div>
</div>
```

**Styling:**
- Glassmorphism background
- Glow effect on hover
- Animated number counting
- Context-aware colors (red for negative trends)
- Skeleton loading state

#### 2. Quick Action Buttons
```html
<button class="quick-action" data-action="new-leichte">
  <div class="quick-action-icon">📝</div>
  <div class="quick-action-content">
    <span class="quick-action-title">Neue Vorkalkulation</span>
    <span class="quick-action-subtitle">Leichte Kalkulation</span>
  </div>
  <svg class="quick-action-arrow">...</svg>
</button>
```

**Styling:**
- Gradient background on hover
- Icon with subtle animation (float, pulse)
- Arrow slides in on hover
- Ripple effect on click
- Keyboard accessible

#### 3. Project Cards
```html
<div class="project-card">
  <div class="project-card-header">
    <div class="project-badge">kWp: 10.5</div>
    <div class="project-marge positive">28%</div>
  </div>
  <h3 class="project-title">PV-Anlage Sonnenweg</h3>
  <p class="project-subtitle">PTR Energie GmbH (peter.at)</p>
  <div class="project-meta">
    <span>📅 12.12.2026</span>
    <span>👤 Max Mustermann</span>
  </div>
  <div class="project-footer">
    <span class="project-status">In Arbeit</span>
    <button class="project-action">Öffnen →</button>
  </div>
</div>
```

**Styling:**
- Elevated glassmorphism
- Hover lift effect (translateY)
- Marge color coding (green > 25%, yellow 20-25%, red < 20%)
- Loading skeleton
- Smooth transitions

### Micro-interactions

#### Loading States
- **Skeleton screens** for all data loading
- **Shimmer effect** on skeletons
- **Progress indicators** for long operations
- **Spinner** for button loading states

#### Hover Effects
- **Lift effect** on cards (translateY -2px)
- **Glow effect** on primary buttons
- **Color shift** on interactive elements
- **Scale effect** on icons (1.05x)

#### Click Effects
- **Ripple effect** on buttons
- **Scale down** on press (0.98x)
- **Success animation** on save
- **Error shake** on validation errors

#### Transitions
- **Page transitions** (fade + slide)
- **Modal transitions** (scale + fade)
- **List item transitions** (staggered fade in)
- **Theme transitions** (smooth color morph)

---

## 📝 TEMPLATES SYSTEM

### Template Structure
```javascript
{
  id: 'template-10kwp-ziegeldach',
  name: '10kWp Ziegeldach Standard',
  description: 'Standard-Vorkalkulation für Einfamilienhaus mit Ziegeldach',
  category: 'vorkalk',
  icon: '🏠',
  type: 'pv-kalk' | 'messtool' | 'admin',
  data: {
    // Complete project data structure
    prj: {...},
    pos: [...],
    kab: [...],
    rules: {...},
    opt: {...}
  },
  metadata: {
    createdBy: 'admin',
    createdAt: '2026-12-14',
    usageCount: 0,
    isDefault: true
  }
}
```

### Template Categories
- **PV-Kalkulation:** 10kWp, 20kWp, 50kWp standards
- **Nachkalkulation:** Nachkalk Template
- **peter.at:** peter.at Standard
- **Messtool:** Standard-Messblatt, Wochen-Planung
- **Custom:** User-created templates

### Template UI
- Grid view with preview images
- Category filters
- Search functionality
- "Use Template" button
- "Preview" modal
- "Duplicate" and "Edit" options (admin only)

---

## 🔍 FILTERS & SEARCH

### Filter Panel
```html
<div class="filter-panel">
  <div class="filter-section">
    <h4>Status</h4>
    <div class="filter-options">
      <label><input type="checkbox" value="in_arbeit"> In Arbeit</label>
      <label><input type="checkbox" value="angebot"> Angebot</label>
      <label><input type="checkbox" value="bauphase"> Bauphase</label>
      <label><input type="checkbox" value="abgeschlossen"> Abgeschlossen</label>
    </div>
  </div>
  
  <div class="filter-section">
    <h4>Modus</h4>
    <div class="filter-options">
      <label><input type="checkbox" value="leicht"> Leicht</label>
      <label><input type="checkbox" value="detail"> Detail</label>
      <label><input type="checkbox" value="nach"> Nachkalk</label>
      <label><input type="checkbox" value="messtool"> Messtool</label>
    </div>
  </div>
  
  <div class="filter-section">
    <h4>Marge</h4>
    <div class="filter-options">
      <label><input type="checkbox" value="lt_20"> &lt; 20%</label>
      <label><input type="checkbox" value="20_30"> 20-30%</label>
      <label><input type="checkbox" value="gt_30"> &gt; 30%</label>
    </div>
  </div>
  
  <div class="filter-section">
    <h4>Datum</h4>
    <div class="filter-options">
      <label><input type="checkbox" value="7_days"> Letzte 7 Tage</label>
      <label><input type="checkbox" value="30_days"> Letzte 30 Tage</label>
      <label><input type="checkbox" value="year"> Dieses Jahr</label>
    </div>
  </div>
  
  <button class="filter-clear">Filter zurücksetzen</button>
</div>
```

### Search
- Real-time search with debounce (300ms)
- Search across: Project name, AN number, agent, status
- Search highlighting in results
- Recent searches dropdown
- Keyboard shortcut: Ctrl+K / Cmd+K

---

## 📊 DATA VISUALIZATION

### Charts (Optional but Recommended)
- **Marge distribution** (pie chart)
- **Projects over time** (line chart)
- **Top agents** (bar chart)
- **Revenue forecast** (area chart)

### Implementation
- Use lightweight chart library (Chart.js or D3.js)
- Lazy load charts (only when dashboard visible)
- Responsive design for all screen sizes
- Dark mode support
- Export charts as images

---

## ♿ ACCESSIBILITY

### WCAG 2.1 AA Compliance
- **Color contrast:** Minimum 4.5:1 for normal text, 3:1 for large text
- **Keyboard navigation:** All interactive elements keyboard accessible
- **Screen reader:** Proper ARIA labels and roles
- **Focus indicators:** Visible focus states
- **Reduced motion:** Respect `prefers-reduced-motion`
- **Alt text:** All images have descriptive alt text
- **Form labels:** All form inputs have associated labels

### Implementation
```html
<!-- Proper ARIA usage -->
<button aria-label="Neues Projekt erstellen" aria-describedby="new-project-desc">
  <span class="sr-only">Neues Projekt</span>
  <svg aria-hidden="true">...</svg>
</button>

<!-- Focus management -->
<div tabindex="0" role="button" aria-pressed="false">
  Toggle Dark Mode
</div>
```

---

## 🚀 IMPLEMENTATION PRIORITY

### Phase 1: Foundation (Week 1-2)
1. **Design System** - Colors, typography, spacing
2. **Authentication** - Login, roles, permissions
3. **Custom Roles** - Role definition system
4. **Layout Structure** - Sidebar, top bar, main content
5. **Dashboard** - Welcome screen with quick actions

### Phase 2: PV-Kalkulation (Week 3-4)
6. **PV-Kalkulation Core** - Modes, positions, calculations
7. **Reports-Generator** - PDF, Excel exports
8. **Templates** - Template system
9. **Live-Vorschau** - Real-time calculations

### Phase 3: Messtool (Week 5-6)
10. **Messtool Core** - Messblatt, Wocheneinteilung, Leitungsberechnung
11. **Export** - PDF/Excel export
12. **Integration** - Shared design system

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
- [ ] Dark/light mode is **perfect** with no issues
- [ ] Mobile experience is **flawless**
- [ ] Accessibility is **WCAG 2.1 AA** compliant
- [ ] Both tools look **identical** (unified design)

### Performance
- [ ] FCP < 1.0s
- [ ] LCP < 2.5s
- [ ] TTI < 3.5s
- [ ] Bundle size < 500KB
- [ ] No layout shifts

### Functionality
- [ ] PV-Kalkulation works **perfectly**
- [ ] Messtool works **perfectly** (only 3 features)
- [ ] Admin Management is **intuitive**
- [ ] Custom roles work **correctly**
- [ ] Stücklisten upload works **reliably**
- [ ] Preislisten import works **accurately**
- [ ] Templates can be **created and used**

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
- 🎭 **UNIFIED DESIGN** - Both tools must look identical
- 🧠 **DEVELOPER INSIGHTS** - Use the patterns and best practices from the Developer Insights section

**NOW BUILD SOMETHING INCREDIBLE.** 🔥
