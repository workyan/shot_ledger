import type { Metadata } from "next";
import "./globals.css";

export const metadata: Metadata = {
  title: "ShotLedger App Store Screenshots",
  description: "Exportable App Store screenshots for ShotLedger.",
};

export default function RootLayout({
  children,
}: Readonly<{
  children: React.ReactNode;
}>) {
  return (
    <html lang="zh-CN">
      <body>{children}</body>
    </html>
  );
}
