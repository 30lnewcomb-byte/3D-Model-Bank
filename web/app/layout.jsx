import './globals.css';

export const metadata = {
  title: '3D Model Bank',
  description: 'Personal 3D model archive and routing system.'
};

export default function RootLayout({ children }) {
  return (
    <html lang="en">
      <body>{children}</body>
    </html>
  );
}
