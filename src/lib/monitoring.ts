/* eslint-disable import/no-unresolved */
/**
 * Monitoring and Error Tracking
 * Integrates with Sentry for production error tracking
 * Note: @sentry/react is dynamically imported and is an optional dependency
 */

interface MonitoringConfig {
  dsn?: string;
  environment: string;
  sampleRate: number;
  enabled: boolean;
}

class Monitoring {
  private config: MonitoringConfig;
  private initialized = false;

  constructor() {
    this.config = {
      dsn: import.meta.env.VITE_SENTRY_DSN,
      environment: import.meta.env.MODE,
      sampleRate: import.meta.env.PROD ? 0.1 : 1.0,
      enabled: import.meta.env.PROD && !!import.meta.env.VITE_SENTRY_DSN,
    };
  }

  /**
   * Initialize monitoring service
   */
  async init() {
    if (!this.config.enabled || this.initialized) {
      return;
    }

    try {
      // Dynamically import Sentry only in production
      const Sentry = await import('@sentry/react');

      Sentry.init({
        dsn: this.config.dsn,
        environment: this.config.environment,
        tracesSampleRate: this.config.sampleRate,
        integrations: [
          Sentry.browserTracingIntegration(),
          Sentry.replayIntegration({
            maskAllText: true,
            blockAllMedia: true,
          }),
        ],
        beforeSend(event, hint) {
          // Filter out some errors
          if (event.exception) {
            const error = hint.originalException;
            // Ignore network errors in development
            if (error instanceof Error && error.message.includes('Failed to fetch')) {
              return null;
            }
          }
          return event;
        },
      });

      this.initialized = true;
      console.log('[Monitoring] Initialized successfully');
    } catch (error) {
      console.error('[Monitoring] Failed to initialize:', error);
    }
  }

  /**
   * Capture an exception
   */
  captureException(error: Error, context?: Record<string, unknown>) {
    if (!this.config.enabled) {
      console.error('[Monitoring] Error:', error, context);
      return;
    }

    import('@sentry/react').then((Sentry) => {
      if (context) {
        Sentry.setContext('additional', context);
      }
      Sentry.captureException(error);
    });
  }

  /**
   * Capture a message
   */
  captureMessage(message: string, level: 'info' | 'warning' | 'error' = 'info') {
    if (!this.config.enabled) {
      console.log(`[Monitoring] ${level.toUpperCase()}:`, message);
      return;
    }

    import('@sentry/react').then((Sentry) => {
      Sentry.captureMessage(message, level);
    });
  }

  /**
   * Set user context
   */
  setUser(user: { id: string; email?: string } | null) {
    if (!this.config.enabled) {
      return;
    }

    import('@sentry/react').then((Sentry) => {
      Sentry.setUser(user);
    });
  }

  /**
   * Add breadcrumb for debugging
   */
  addBreadcrumb(message: string, category: string, data?: Record<string, unknown>) {
    if (!this.config.enabled) {
      return;
    }

    import('@sentry/react').then((Sentry) => {
      Sentry.addBreadcrumb({
        message,
        category,
        data,
        level: 'info',
      });
    });
  }
}

export const monitoring = new Monitoring();
export default monitoring;
