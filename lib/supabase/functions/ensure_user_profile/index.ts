// supabase/functions/ensure_user_profile/index.ts
// Ensures an application profile exists for the authenticated user.
// Returns the profile row from public.users.
import { serve } from "https://deno.land/std@0.224.0/http/server.ts";
import { createClient } from "https://esm.sh/@supabase/supabase-js@2.44.4";

const CORS_HEADERS = {
  "access-control-allow-origin": "*",
  "access-control-allow-headers": "authorization, x-client-info, apikey, content-type",
  "access-control-allow-methods": "POST, OPTIONS",
  "access-control-max-age": "86400",
};

serve(async (req) => {
  if (req.method === "OPTIONS") {
    return new Response("ok", { headers: { ...CORS_HEADERS } });
  }

  try {
    const supabaseUrl = Deno.env.get("SUPABASE_URL");
    const anonKey = Deno.env.get("SUPABASE_ANON_KEY");
    if (!supabaseUrl || !anonKey) {
      return new Response(JSON.stringify({ ok: false, error: "Missing Supabase env" }), {
        status: 500,
        headers: { "content-type": "application/json", ...CORS_HEADERS },
      });
    }

    const supabase = createClient(supabaseUrl, anonKey, {
      global: {
        headers: { Authorization: req.headers.get("Authorization") ?? "" },
      },
    });

    const { data: authData, error: authError } = await supabase.auth.getUser();
    if (authError || !authData?.user) {
      return new Response(JSON.stringify({ ok: false, error: "Unauthorized" }), {
        status: 401,
        headers: { "content-type": "application/json", ...CORS_HEADERS },
      });
    }

    const user = authData.user;
    const now = new Date().toISOString();

    const fullName = (user.user_metadata?.full_name as string | undefined) || user.email || "New Player";
    const email = user.email ?? null;
    const phone = user.phone ?? null;

    // Try to fetch existing profile
    const { data: existing, error: selectError } = await supabase
      .from("users")
      .select("*")
      .eq("id", user.id)
      .maybeSingle();

    if (selectError) {
      return new Response(JSON.stringify({ ok: false, error: selectError.message }), {
        status: 400,
        headers: { "content-type": "application/json", ...CORS_HEADERS },
      });
    }

    if (existing) {
      // Patch missing fields
      const patch: Record<string, unknown> = {};
      if (!existing.email && email) patch.email = email;
      if (!existing.phone && phone) patch.phone = phone;
      if (Object.keys(patch).length > 0) {
        patch.updated_at = now;
        const { error: updateError, data: updatedRows } = await supabase
          .from("users")
          .update(patch)
          .eq("id", user.id)
          .select();
        if (updateError) {
          return new Response(JSON.stringify({ ok: false, error: updateError.message }), {
            status: 400,
            headers: { "content-type": "application/json", ...CORS_HEADERS },
          });
        }
        return new Response(JSON.stringify({ ok: true, user: updatedRows?.[0] ?? existing }), {
          headers: { "content-type": "application/json", ...CORS_HEADERS },
        });
      }
      return new Response(JSON.stringify({ ok: true, user: existing }), {
        headers: { "content-type": "application/json", ...CORS_HEADERS },
      });
    }

    // Create new profile with football defaults
    const row = {
      id: user.id,
      name: fullName,
      role: "PLAYER",
      avatar: "⚽",
      level: 0,
      badge: "",
      wallet_balance: 0,
      followers_count: 0,
      distance: 0,
      email,
      phone,
      created_at: now,
      updated_at: now,
    };

    const { data: inserted, error: insertError } = await supabase
      .from("users")
      .insert(row)
      .select()
      .maybeSingle();

    if (insertError) {
      return new Response(JSON.stringify({ ok: false, error: insertError.message }), {
        status: 400,
        headers: { "content-type": "application/json", ...CORS_HEADERS },
      });
    }

    return new Response(JSON.stringify({ ok: true, user: inserted }), {
      headers: { "content-type": "application/json", ...CORS_HEADERS },
    });
  } catch (e) {
    return new Response(JSON.stringify({ ok: false, error: String(e) }), {
      status: 500,
      headers: { "content-type": "application/json", ...CORS_HEADERS },
    });
  }
});
