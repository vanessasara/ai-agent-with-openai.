import type { Metadata } from 'next';
import './globals.css';

export const metadata: Metadata = {
  title: 'AI Math Tutor',
  description: 'Chat with an AI math tutor powered by Gemini',
};

export default function RootLayout({
  children,
}: {
  children: React.ReactNode;
}) {
  return (
    <html lang="en">
      <body className="bg-gray-50">{children}</body>
    </html>
  );
}
