(function () {
  // Use the exact values from Project Settings → API
  window.SUPABASE_URL = "https://bbynwayhtrtxaozemepb.supabase.co";
  // Put your publishable anon key here. Don't use the service_role key in frontend.
  window.SUPABASE_ANON_KEY = "sb_publishable_95SDa8phbExD1VlgM1R7qg_KxYHLD6X";

  if (!window.supabase) return;

  // Guardrails: avoid common copy/paste mistakes that cause ERR_NAME_NOT_RESOLVED.
  if (
    !window.SUPABASE_URL ||
    window.SUPABASE_URL.includes("...") ||
    window.SUPABASE_URL.includes(".supabase.co.supabase.co") ||
    !/^https:\/\/[a-z0-9-]+\.supabase\.co\/?$/.test(window.SUPABASE_URL)
  ) {
    console.error(
      "Invalid SUPABASE_URL. Copy the exact Project URL from Supabase → Settings → API."
    );
  }

  window.supabaseClient = window.supabase.createClient(
    window.SUPABASE_URL,
    window.SUPABASE_ANON_KEY
  );
})(); 