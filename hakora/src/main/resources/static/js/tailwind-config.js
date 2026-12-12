/* Shared Tailwind (CDN) theme for all Hakora pages – "fresh market" design.
   Load this right AFTER https://cdn.tailwindcss.com

   New design colours: hk-* (e.g. bg-hk-green, text-hk-ink, bg-hk-soft).
   The old names brand-* and cream-* still work: they now point to the new greens and backgrounds,
   so pages that were not restyled yet already use the new palette. */
tailwind.config = {
  theme: {
    extend: {
      colors: {
        hk: {
          green:   '#285943', // primary buttons, links
          ink:     '#1B4332', // headings, footer, cart button
          green2:  '#3E7A5C',
          mint:    '#7FB894', // decoration
          pale:    '#D3E9DC', // chips, soft fills
          honey:   '#F2C078', // count badges, small highlights (dark text on it)
          amber:   '#8A5A12', // accent text
          page:    '#F5FAF6', // page background
          soft:    '#E8F2EC', // soft areas / panels
          hero:    '#EAF3EE', // hero background
          text:    '#1F2A24',
          muted:   '#55615A', // secondary text
          line:    'rgba(31,42,36,.09)',  // borders
          strong:  'rgba(31,42,36,.22)',  // strong borders (inputs, secondary buttons)
          divider: '#E2ECE5',
          danger:  '#A63A2E',
          foot:    '#CFE3D7', // footer text
          pink:    '#F7E6E3', // pastel tiles
          cream:   '#F6F0D9',
          sage:    '#DDEBE5',
          lav:     '#E8E4F3',
          lime:    '#E4F0DA',
        },
        // Old names, mapped to the new palette
        brand: {
          50:  '#EEF6F1',
          100: '#E2ECE5',
          200: '#D3E9DC',
          500: '#3E7A5C',
          600: '#3E7A5C',
          700: '#285943',
          800: '#1F4A37',
          900: '#1B4332',
        },
        cream: {
          50:  '#F5FAF6',
          100: '#E8F2EC',
          200: '#E2ECE5',
        },
      },
      fontFamily: {
        sans:  ['"Readex Pro"', 'system-ui', 'sans-serif'],
        serif: ['"Readex Pro"', 'system-ui', 'sans-serif'],
      },
      boxShadow: {
        card: '0 1px 2px rgba(27,67,50,.05), 0 8px 24px rgba(27,67,50,.07)',
      },
      screens: {
        nav: '1080px', // header: full navigation from 1080px, menu button below
      },
    },
  },
};
