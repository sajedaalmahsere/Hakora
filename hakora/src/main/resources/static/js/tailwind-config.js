/* Shared Tailwind (CDN) theme for all Hakora pages.
   Load this right AFTER https://cdn.tailwindcss.com
   The "warm heritage" colours are the same as the --hk-* variables in css/hakoura.css. */
tailwind.config = {
  theme: {
    extend: {
      colors: {
        /* Warm heritage design.
           green, amber and stone use DEFAULT so Tailwind's own scales
           (e.g. text-amber-900, bg-amber-100) keep working. */
        green: {
          DEFAULT: '#285943',  // bg-green, text-green
          ink: '#1E4433',      // hover: bg-green-ink
        },
        mint:  '#72A98F',
        pale:  '#C8E0D2',
        honey: '#F2C078',      // accent on dark backgrounds only
        amber: {
          DEFAULT: '#8A4F10',  // accent text on light backgrounds
        },
        sand: {
          DEFAULT: '#F3EBDC',  // page background
          2: '#EDE4D3',        // image frames: bg-sand-2
        },
        panel: '#F7F0E3',      // cream cards
        stone: {
          DEFAULT: '#D9CDB9',  // text on charcoal
        },
        ink: {
          DEFAULT: '#2E2A26',  // text + charcoal surfaces
          2: '#5F5648',        // secondary text: text-ink-2
        },
        line: {
          DEFAULT: 'rgba(46, 42, 38, .14)',  // border-line
          strong: 'rgba(46, 42, 38, .28)',   // border-line-strong
        },
        danger: '#A63A2E',

        /* Older colours, still used by pages that are not restyled yet */
        brand: {
          50:  '#f3f6f1',
          100: '#e6eee2',
          200: '#cddcc5',
          500: '#3f6b4f',
          600: '#2f5a40',
          700: '#244a35',
          800: '#1c3a2a',
          900: '#142a1f',
        },
        cream: {
          50:  '#fbf9f4',
          100: '#f6f2e8',
          200: '#ece5d4',
        },
      },
      fontFamily: {
        sans:    ['Jost', 'Tajawal', 'system-ui', 'sans-serif'],
        serif:   ['"Cormorant Garamond"', 'Amiri', 'Georgia', 'serif'],
        display: ['"Cormorant Garamond"', 'Amiri', 'Georgia', 'serif'],
      },
      borderRadius: {
        card: '22px',
        frame: '16px',
        feature: '32px',
      },
      maxWidth: {
        container: '1240px',
      },
      boxShadow: {
        card: '0 10px 30px -12px rgba(20, 42, 31, 0.25)',
      },
    },
  },
};
