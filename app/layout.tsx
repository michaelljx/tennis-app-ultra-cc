import type {Metadata} from 'next';
import {Cormorant_Garamond, Outfit, IBM_Plex_Mono} from 'next/font/google';
import './globals.css'; // Global styles
import { BottomNav } from '@/components/BottomNav';
import { AICompanion } from '@/components/AICompanion';

const cormorant = Cormorant_Garamond({
  subsets: ['latin'],
  weight: ['400', '500', '600', '700'],
  variable: '--font-cormorant',
});

const outfit = Outfit({
  subsets: ['latin'],
  weight: ['400', '500', '600', '700'],
  variable: '--font-outfit',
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
    <html lang="en" className={`${cormorant.variable} ${outfit.variable} ${ibmPlexMono.variable}`}>
      <body className="font-sans text-[#F2EDE4] bg-[#0F0D0B] antialiased pb-24" suppressHydrationWarning>
        <main className="max-w-md mx-auto min-h-screen relative">
          {children}
          <AICompanion hideFloatingButton={true} />
        </main>
        <BottomNav />
      </body>
    </html>
  );
}
