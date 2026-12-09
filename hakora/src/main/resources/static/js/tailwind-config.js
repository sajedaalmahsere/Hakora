/* Shared Tailwind (CDN) theme for all Hakora pages.
   Load this right AFTER https://cdn.tailwindcss.com */
tailwind.config = {
  theme: {
    extend: {
      colors: {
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
        sans:  ['"IBM Plex Sans Arabic"', 'Inter', 'system-ui', 'sans-serif'],
        serif: ['"Noto Serif"', '"IBM Plex Sans Arabic"', 'serif'],
      },
      boxShadow: {
        card: '0 10px 30px -12px rgba(20, 42, 31, 0.25)',
      },
    },
  },
};
