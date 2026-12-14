# PV-Kalkulation Tool - WORLD-CLASS UX/UI ENGINEERING BRIEF

**Projekt:** PV-Kalkulation SOLPRO · peter.at
**Agent:** ChatGPT Astra 6.3 (Ultra Mode)
**Hosting:** GitHub Pages + Supabase
**Integration:** MCP/API Verknüpfung verfügbar
**Stand:** 14.12.2026
**Priorität:** ABSOLUTE EXCELLENCE

---

## 🎯 MISSION STATEMENT

Baue ein **world-class** PV-Kalkulationstool, das **brutal gut aussieht** und **ultra-schnell** funktioniert. Das Design muss **Apple-, Linear-, Vercel-Niveau** erreichen. Jede Interaktion soll **premium-feeling** sein mit smooth animations, perfect typography, und contextual intelligence.

**Design-Leitprinzipien:**
- ✨ **Flawless 60fps** animations everywhere
- 🎭 **Glassmorphism** mit elevated shadows und depth
- 🌈 **Dynamic theming** (perfect light/dark mode)
- ⚡ **Instant feedback** für jede User-Action
- 🧠 **Contextual intelligence** (smart defaults, predictive UI)
- 📱 **Mobile-first** but desktop-optimized
- ♿ **WCAG 2.1 AA** accessibility standard

---

## 🏗️ ARCHITECTURE CONSTRAINTS

### Hosting
- **Frontend:** GitHub Pages (static site)
- **Backend:** Supabase (PostgreSQL + Auth + Edge Functions)
- **CDN:** GitHub Pages global CDN
- **Build:** Keine Build-Tools - pure HTML/CSS/JS (vanilla)

### Performance Requirements
- **First Contentful Paint (FCP):** < 1.0s
- **Largest Contentful Paint (LCP):** < 2.5s
- **Time to Interactive (TTI):** < 3.5s
- **Cumulative Layout Shift (CLS):** < 0.1
- **First Input Delay (FID):** < 100ms
- **Bundle size:** < 500KB total (gzipped)
- **Animation performance:** 60fps stable

### Browser Support
- Chrome/Edge: Latest 2 versions
- Firefox: Latest 2 versions
- Safari: Latest 2 versions
- Mobile: iOS 15+, Android 10+

---

## 🎨 DESIGN SYSTEM SPECIFICATION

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

---

## 🎯 DASHBOARD SPECIFICATION

### Layout Structure
```
┌─────────────────────────────────────────────────────────────┐
│  TOP BAR (64px)                                             │
│  [Logo] [Search] [Notifications] [User Menu] [Theme Toggle] │
├─────────────────────────────────────────────────────────────┤
│  SIDEBAR (280px) │  MAIN CONTENT                           │
│                  │                                         │
│  📊 Dashboard    │  ┌───────────────────────────────────┐  │
│  📁 Projekte     │  │ WELCOME BACK                       │  │
│  📝 Vorlagen     │  │ Good morning, [Name]!              │  │
│  ⚙️ Einstellungen│  └───────────────────────────────────┘  │
│                  │                                         │
│                  │  ┌──────────────┬──────────────┬──────┐ │
│                  │  │ 📈 Stats 1   │ 📈 Stats 2   │ Stat │ │
│                  │  └──────────────┴──────────────┴──────┘ │
│                  │                                         │
│                  │  ┌───────────────────────────────────┐  │
│                  │  │ ⚡ QUICK ACTIONS                   │  │
│                  │  │ [Vorkalk leicht] [Vorkalk detail] │  │
│                  │  │ [Nachkalk] [peter.at] [Neue Vorl.]│  │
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
- **Vorkalkulation:** 10kWp, 20kWp, 50kWp standards
- **Nachkalkulation:** Nachkalk Template
- **peter.at:** peter.at Standard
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

### Phase 1: Foundation (Week 1)
1. **Design System** - Colors, typography, spacing
2. **Layout Structure** - Sidebar, top bar, main content
3. **Dashboard Shell** - Empty dashboard with placeholders
4. **Navigation** - Sidebar navigation working

### Phase 2: Core Features (Week 2)
5. **Stats Cards** - Live data from Supabase
6. **Quick Actions** - All quick action buttons functional
7. **Project Cards** - Recent projects list
8. **Search** - Real-time search functionality

### Phase 3: Templates (Week 3)
9. **Template System** - Supabase table for templates
10. **Template UI** - Grid view, filters, search
11. **Template Creation** - "Save as Template" feature
12. **Template Usage** - "Create from Template" flow

### Phase 4: Polish (Week 4)
13. **Filters** - Full filter panel
14. **Animations** - All micro-interactions
15. **Dark Mode** - Perfect theme switching
16. **Mobile Optimization** - Responsive design
17. **Accessibility** - WCAG compliance
18. **Performance** - Optimize for Core Web Vitals

---

## 📦 TECHNICAL REQUIREMENTS

### JavaScript Modules
```javascript
// Recommended module structure
const App = {
  init() { ... },
  router: { ... },
  state: { ... },
  ui: { ... },
  api: { ... },
  utils: { ... }
};
```

### State Management
- Simple state object (no external library needed)
- Reactive updates with vanilla JS
- Local storage for user preferences
- Supabase for persistent data

### API Integration
- Supabase client initialization
- Auth state management
- Real-time subscriptions (optional)
- Error handling and retry logic

### Performance Optimizations
- Lazy loading for images
- Debounced search
- Virtual scrolling for long lists (if needed)
- Code splitting (if using modules)
- Minification and compression

---

## 🎨 VISUAL REFERENCES

### Inspiration
- **Linear App** - Clean, fast, keyboard-first
- **Vercel Dashboard** - Modern, developer-focused
- **Stripe Dashboard** - Professional, data-rich
- **Apple HIG** - Human-centered design
- **Tailwind UI** - Component patterns

### Color Psychology
- **Green (#A9C436):** Growth, success, energy (SOLPRO brand)
- **Blue:** Trust, stability, technology
- **Purple:** Creativity, premium feel
- **Orange:** Energy, action
- **Red:** Urgency, errors, warnings

### Typography Inspiration
- **Inter:** Modern, readable, versatile
- **JetBrains Mono:** Developer-friendly, code
- **SF Pro:** Apple-quality, native feel

---

## ✅ SUCCESS CRITERIA

### Design Excellence
- [ ] Design looks **brutal gut** - premium, polished, world-class
- [ ] All animations are **smooth 60fps**
- [ ] Dark/light mode is **perfect** with no issues
- [ ] Mobile experience is **flawless**
- [ ] Accessibility is **WCAG 2.1 AA** compliant

### Performance
- [ ] FCP < 1.0s
- [ ] LCP < 2.5s
- [ ] TTI < 3.5s
- [ ] Bundle size < 500KB
- [ ] No layout shifts

### Functionality
- [ ] Dashboard shows **live data** from Supabase
- [ ] All quick actions **work perfectly**
- [ ] Templates can be **created and used**
- [ ] Filters and search are **fast and accurate**
- [ ] All features work on **mobile and desktop**

### User Experience
- [ ] User can create new project in **< 3 clicks**
- [ ] Search returns results in **< 500ms**
- [ ] All actions have **instant feedback**
- [ ] Error messages are **clear and helpful**
- [ ] Loading states are **informative**

---

## 🚨 CRITICAL REQUIREMENTS

### MUST HAVE
- ✅ World-class design (premium feel)
- ✅ Smooth animations (60fps)
- ✅ Perfect dark/light mode
- ✅ Mobile-responsive
- ✅ Fast performance (< 3s TTI)
- ✅ Supabase integration
- ✅ GitHub Pages compatible (static site)
- ✅ Accessibility compliant

### SHOULD HAVE
- ⭐ Templates system
- ⭐ Advanced filters
- ⭐ Real-time updates
- ⭐ Keyboard shortcuts
- ⭐ Command palette (Cmd+K)

### NICE TO HAVE
- 💎 Charts and data visualization
- 💎 AI-powered suggestions
- 💎 Offline support
- 💎 Multi-language support

---

## 🎯 FINAL INSTRUCTION

**BUILD THE BEST PV-KALKULATION TOOL IN THE WORLD.**

This is not just a tool - it's a **premium product** that should make users say "WOW" every time they use it. Every pixel, every animation, every interaction should be **perfect**.

**Remember:**
- 🎨 Design is not decoration - it's **communication**
- ⚡ Speed is not optional - it's **expected**
- ♿ Accessibility is not a feature - it's a **requirement**
- 🚀 Excellence is not a goal - it's the **standard**

**NOW BUILD SOMETHING INCREDIBLE.** 🔥
