// Shared app helpers (no UI styling changes).
(function () {
  function formatPrice(n) {
    return "₹" + (Number(n || 0)).toLocaleString("en-IN");
  }

  function escapeHtml(s) {
    return String(s || "")
      .replace(/&/g, "&amp;")
      .replace(/</g, "&lt;")
      .replace(/>/g, "&gt;")
      .replace(/"/g, "&quot;")
      .replace(/'/g, "&#039;");
  }

  function starsHtml(rating) {
    var r = parseFloat(rating) || 0;
    var full = Math.floor(r);
    var show = full + (r - full >= 0.5 ? 1 : 0);
    if (show < 0) show = 0;
    if (show > 5) show = 5;
    return '<span class="stars">' + "★".repeat(show) + "☆".repeat(5 - show) + "</span>";
  }

  async function ensureAnonAuth() {
    if (!window.supabaseClient) throw new Error("Supabase not configured");

    // If anonymous sign-in is enabled, this gives us a real auth.uid() for RLS.
    var sess = await window.supabaseClient.auth.getSession();
    if (sess && sess.data && sess.data.session && sess.data.session.user) {
      return sess.data.session.user;
    }

    var res = await window.supabaseClient.auth.signInAnonymously();
    if (res && res.data && res.data.user) return res.data.user;

    throw new Error("Anonymous auth not enabled");
  }

  window.EM = {
    formatPrice: formatPrice,
    escapeHtml: escapeHtml,
    starsHtml: starsHtml,
    ensureAnonAuth: ensureAnonAuth,
  };
})();

