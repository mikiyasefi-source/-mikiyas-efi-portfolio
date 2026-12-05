import { Stack } from 'expo-router';
import Head from 'expo-router/head';
import { StatusBar } from 'expo-status-bar';
import { Platform } from 'react-native';

export default function RootLayout() {
  return (
    <>
      {Platform.OS === 'web' && (
        <Head>
          <title>Mikiyas Efi — Personal Portfolio</title>
          <meta
            name="description"
            content="Personal developer portfolio of Mikiyas Efi — interactive 3D motion landing experience, full-stack & Expo React Native projects, and contact suite."
          />
          <meta name="theme-color" content="#0C0C0C" />
          <link rel="preconnect" href="https://fonts.googleapis.com" />
          <link rel="preconnect" href="https://fonts.gstatic.com" crossOrigin="anonymous" />
          <link
            href="https://fonts.googleapis.com/css2?family=Kanit:wght@300;400;500;600;700;800;900&display=swap"
            rel="stylesheet"
          />
        </Head>
      )}
      <StatusBar style="light" backgroundColor="#0C0C0C" />
      <Stack screenOptions={{ headerShown: false, contentStyle: { backgroundColor: '#0C0C0C' } }} />
    </>
  );
}
