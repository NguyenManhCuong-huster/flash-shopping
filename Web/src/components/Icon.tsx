import type { CSSProperties } from 'react';

const paths: Record<string, string> = {
  home: 'M3 10 12 3l9 7v10a1 1 0 0 1-1 1h-5v-7H9v7H4a1 1 0 0 1-1-1Z',
  shopping: 'M3 3h2l2.5 12h11l2-8H6M9 20h.01M18 20h.01',
  fridge: 'M6 3h12v18H6ZM6 10h12M9 6v1M9 14v3',
  meals: 'M4 3v6a3 3 0 0 0 6 0V3M7 3v18M20 3c-4 3-4 8 0 9V3Zm0 9v9',
  recipes: 'M4 4h6a3 3 0 0 1 3 3v14a4 4 0 0 0-4-2H4ZM20 4h-4a3 3 0 0 0-3 3v14a4 4 0 0 1 4-2h3Z',
  suggestions: 'm12 3 2.5 6.5L21 12l-6.5 2.5L12 21l-2.5-6.5L3 12l6.5-2.5Z',
  diet: 'M20 4C8 2 2 10 8 16s14 0 12-12ZM6 20l10-10',
  foods: 'M9 4c0 4 5 4 6 1M9 9c-9-3-7 13 0 12 2-1 4-1 6 0 7 1 9-15 0-12-2 1-4 1-6 0Z',
  stats: 'M4 21V10h4v11M10 21V4h4v17M16 21v-8h4v8',
  ai: 'M5 8h14v12H5ZM12 3v5M9 13h.01M15 13h.01M9 17h6M2 12v4M22 12v4',
  group: 'M8 11a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM2 21v-2a6 6 0 0 1 12 0v2M17 4a4 4 0 0 1 0 8M17 15a5 5 0 0 1 5 5v1',
  profile: 'M12 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8ZM4 21v-1a8 8 0 0 1 16 0v1',
  notifications: 'M5 17h14l-2-3V9A5 5 0 0 0 7 9v5ZM10 21h4',
  admin: 'm12 3 8 3v6c0 5-8 9-8 9S4 17 4 12V6ZM9 12l2 2 4-4',
  logout: 'M9 4H4v16h5M10 12h11m-4-4 4 4-4 4',
  menu: 'M4 6h16M4 12h16M4 18h16',
  basket: 'M3 9h18l-2 12H5ZM7 9l5-7 5 7M9 13v4M15 13v4',
};

export function Icon({ name, size = 20, style }: { name: string; size?: number; style?: CSSProperties }) {
  return (
    <svg
      width={size}
      height={size}
      viewBox="0 0 24 24"
      fill="none"
      stroke="currentColor"
      strokeWidth="1.7"
      strokeLinecap="round"
      strokeLinejoin="round"
      aria-hidden="true"
      style={style}
    >
      <path d={paths[name] ?? paths.foods} />
    </svg>
  );
}
