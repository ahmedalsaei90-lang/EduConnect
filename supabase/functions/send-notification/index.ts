/* eslint-disable import/no-unresolved */
// Edge Function: Send Notification
// Handles sending notifications to users (email, push, in-app)
// Note: Uses Deno imports which ESLint cannot resolve

import { serve } from 'https://deno.land/std@0.168.0/http/server.ts';
import { createClient } from 'https://esm.sh/@supabase/supabase-js@2';

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

interface NotificationRequest {
  user_ids: string[];
  type: string;
  title: string;
  message: string;
  data?: Record<string, unknown>;
  action_url?: string;
  send_email?: boolean;
  send_push?: boolean;
}

serve(async (req) => {
  // Handle CORS preflight
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseClient = createClient(
      Deno.env.get('SUPABASE_URL') ?? '',
      Deno.env.get('SUPABASE_ANON_KEY') ?? '',
      {
        global: {
          headers: { Authorization: req.headers.get('Authorization')! },
        },
      }
    );

    // Get request body
    const requestData: NotificationRequest = await req.json();
    const {
      user_ids,
      type,
      title,
      message,
      data = {},
      action_url,
      send_email = false,
      send_push = false,
    } = requestData;

    // Validate required fields
    if (!user_ids || !type || !title || !message) {
      throw new Error('Missing required fields');
    }

    // Create in-app notifications
    const notifications = user_ids.map((user_id) => ({
      user_id,
      type,
      title,
      message,
      data,
      action_url,
    }));

    const { data: createdNotifications, error: dbError } = await supabaseClient
      .from('notifications')
      .insert(notifications)
      .select();

    if (dbError) throw dbError;

    // TODO: Send email notifications if requested
    if (send_email) {
      // Integrate with email service (SendGrid, Resend, etc.)
      console.log('Email notifications would be sent here');
    }

    // TODO: Send push notifications if requested
    if (send_push) {
      // Integrate with push service (FCM, APNS, etc.)
      console.log('Push notifications would be sent here');
    }

    return new Response(
      JSON.stringify({
        success: true,
        notifications: createdNotifications,
        count: createdNotifications?.length || 0,
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 200,
      }
    );
  } catch (error) {
    return new Response(
      JSON.stringify({
        success: false,
        error: error instanceof Error ? error.message : 'Unknown error',
      }),
      {
        headers: { ...corsHeaders, 'Content-Type': 'application/json' },
        status: 400,
      }
    );
  }
});
