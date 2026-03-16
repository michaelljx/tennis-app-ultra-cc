import type {Metadata} from 'next';
import {Playfair_Display, DM_Sans, IBM_Plex_Mono} from 'next/font/google';
import './globals.css'; // Global styles
import { BottomNav } from '@/components/BottomNav';
import { AICompanion } from '@/components/AICompanion';

const playfair = Playfair_Display({
  subsets: ['latin'],
  variable: '--font-playfair',
});

const dmSans = DM_Sans({
  subsets: ['latin'],
  weight: ['400', '500', '700'],
  variable: '--font-dm-sans',
});

const ibmPlexMono = IBM_Plex_Mono({
  subsets: ['latin'],
  weight: ['400', '500', '600', '700'],
  variable: '--font-ibm-plex-mono',
});

export const metadata: Metadata = {
  title: 'TennisAI - ACE',
  description: 'AI-native tennis lifestyle app',
};

export default function RootLayout({children}: {children: React.ReactNode}) {
  return (
    <html lang="en" className={`${playfair.variable} ${dmSans.variable} ${ibmPlexMono.variable}`}>
      <body className="font-sans text-[#1A1A18] bg-[#FFFFFF] antialiased pb-24" suppressHydrationWarning>
        <main className="max-w-md mx-auto min-h-screen relative">
          {children}
          <AICompanion hideFloatingButton={true} />
        </main>
        <BottomNav />
      </body>
    </html>
  );
}
