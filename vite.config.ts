import { defineConfig, loadEnv } from 'vite';
import react from '@vitejs/plugin-react-swc';
import federation from '@originjs/vite-plugin-federation';
import { VitePWA } from 'vite-plugin-pwa';
import path from 'path';

// https://vitejs.dev/config/
export default defineConfig(({ mode }) => {
  const env = loadEnv(mode, process.cwd(), '');

  return {
    plugins: [
      react(),
      federation({
        name: 'host-app',
        remotes: {
          auth: 'http://localhost:3001/assets/remoteEntry.js',
          dashboard: 'http://localhost:3002/assets/remoteEntry.js',
          classroom: 'http://localhost:3003/assets/remoteEntry.js',
          assignments: 'http://localhost:3004/assets/remoteEntry.js',
          resources: 'http://localhost:3005/assets/remoteEntry.js',
          analytics: 'http://localhost:3006/assets/remoteEntry.js',
        },
        exposes: {
          './LibSupabase': './src/lib/supabase.ts',
          './Store': './src/store/index.ts',
          './Shell': './src/components/Shell.tsx',
        },
        shared: {
          react: {
            singleton: true,
            requiredVersion: '^18.3.1',
          },
          'react-dom': {
            singleton: true,
            requiredVersion: '^18.3.1',
          },
          'react-router-dom': {
            singleton: true,
            requiredVersion: '^6.22.0',
          },
          '@reduxjs/toolkit': {
            singleton: true,
            requiredVersion: '^2.2.1',
          },
          'react-redux': {
            singleton: true,
            requiredVersion: '^9.1.0',
          },
          '@supabase/supabase-js': {
            singleton: true,
            requiredVersion: '^2.45.4',
          },
          '@headlessui/react': {
            singleton: true,
          },
          '@heroicons/react': {
            singleton: true,
          },
        },
      }),
      VitePWA({
        registerType: 'autoUpdate',
        includeAssets: ['favicon.ico', 'vite.svg'],
        manifest: {
          name: 'EduConnect',
          short_name: 'EduConnect',
          description: 'Comprehensive K-12 educational platform',
          theme_color: '#3b82f6',
          background_color: '#ffffff',
          display: 'standalone',
          scope: '/',
          start_url: '/',
          orientation: 'portrait-primary',
          // Icons commented out for development - add proper PNG icons for production
          // icons: [
          //   {
          //     src: 'pwa-192x192.png',
          //     sizes: '192x192',
          //     type: 'image/png',
          //   },
          //   {
          //     src: 'pwa-512x512.png',
          //     sizes: '512x512',
          //     type: 'image/png',
          //     purpose: 'any',
          //   },
          // ],
        },
        workbox: {
          globPatterns: ['**/*.{js,css,html,ico,png,svg,woff2}'],
          runtimeCaching: [
            {
              urlPattern: /^https:\/\/fonts\.googleapis\.com\/.*/i,
              handler: 'CacheFirst',
              options: {
                cacheName: 'google-fonts-cache',
                expiration: {
                  maxEntries: 10,
                  maxAgeSeconds: 60 * 60 * 24 * 365, // 1 year
                },
                cacheableResponse: {
                  statuses: [0, 200],
                },
              },
            },
            {
              urlPattern: /^https:\/\/.*\.supabase\.co\/.*/i,
              handler: 'NetworkFirst',
              options: {
                cacheName: 'supabase-api-cache',
                networkTimeoutSeconds: 10,
                expiration: {
                  maxEntries: 50,
                  maxAgeSeconds: 60 * 5, // 5 minutes
                },
                cacheableResponse: {
                  statuses: [0, 200],
                },
              },
            },
          ],
        },
        devOptions: {
          enabled: true,
        },
      }),
    ],
    resolve: {
      alias: {
        '@': path.resolve(__dirname, './src'),
        '@components': path.resolve(__dirname, './src/components'),
        '@features': path.resolve(__dirname, './src/features'),
        '@hooks': path.resolve(__dirname, './src/hooks'),
        '@utils': path.resolve(__dirname, './src/utils'),
        '@types': path.resolve(__dirname, './src/types'),
        '@store': path.resolve(__dirname, './src/store'),
        '@api': path.resolve(__dirname, './src/api'),
        '@lib': path.resolve(__dirname, './src/lib'),
        '@assets': path.resolve(__dirname, './src/assets'),
        '@modules': path.resolve(__dirname, './src/modules'),
      },
    },
    define: {
      'process.env': env,
      __APP_VERSION__: JSON.stringify(process.env.npm_package_version),
    },
    server: {
      port: 3000,
      strictPort: false,
      host: true,
      open: true,
    },
    preview: {
      port: 4173,
      strictPort: false,
      host: true,
      open: true,
    },
    build: {
      target: 'esnext',
      modulePreload: {
        polyfill: true,
      },
      minify: mode === 'production' ? 'esbuild' : false,
      cssCodeSplit: true,
      sourcemap: mode === 'production' ? 'hidden' : true,
      rollupOptions: {
        output: {
          manualChunks: (id) => {
            // Vendor chunks
            if (id.includes('node_modules')) {
              if (
                id.includes('react') ||
                id.includes('react-dom') ||
                id.includes('react-router')
              ) {
                return 'react-vendor';
              }
              if (id.includes('redux') || id.includes('@reduxjs')) {
                return 'redux-vendor';
              }
              if (
                id.includes('@headlessui') ||
                id.includes('@heroicons') ||
                id.includes('framer-motion')
              ) {
                return 'ui-vendor';
              }
              if (id.includes('supabase')) {
                return 'supabase-vendor';
              }
              return 'vendor';
            }

            // Module-based chunks
            if (id.includes('/src/modules/')) {
              const moduleName = id.split('/src/modules/')[1]?.split('/')[0];
              return moduleName ? `module-${moduleName}` : undefined;
            }
          },
          chunkFileNames: 'assets/[name]-[hash].js',
          entryFileNames: 'assets/[name]-[hash].js',
          assetFileNames: 'assets/[name]-[hash].[ext]',
        },
      },
      chunkSizeWarningLimit: 1000,
      reportCompressedSize: false, // Faster builds
    },
    optimizeDeps: {
      include: [
        'react',
        'react-dom',
        'react-router-dom',
        '@reduxjs/toolkit',
        'react-redux',
        '@supabase/supabase-js',
      ],
    },
  };
});
