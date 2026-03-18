import type {Metadata} from 'next';
import {Cormorant_Garamond, Outfit, IBM_Plex_Mono} from 'next/font/google';
import './globals.css'; // Global styles
import { BottomNav } from '@/components/BottomNav';
import { Sidebar } from '@/components/Sidebar';
import { AICompanion } from '@/components/AICompanion';
import { ThemeProvider } from '@/components/ThemeProvider';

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
    <html lang="en" className={`${cormorant.variable} ${outfit.variable} ${ibmPlexMono.variable}`} suppressHydrationWarning>
      <body className="font-sans bg-base text-text-primary antialiased pb-24 md:pb-0" suppressHydrationWarning>
        <ThemeProvider attribute="class" defaultTheme="system" enableSystem>
          <Sidebar />
          <main className="max-w-md mx-auto min-h-screen relative md:max-w-5xl md:ml-60 md:mx-0 md:px-8">
            {children}
            <AICompanion hideFloatingButton={true} />
          </main>
          <BottomNav />
        </ThemeProvider>
      </body>
    </html>
  );
}
