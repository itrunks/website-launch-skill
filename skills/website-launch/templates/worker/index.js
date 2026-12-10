// One canonical origin, then the static site.
// http://… and www.example.com → 301 https://example.com (same path and query).
const CANONICAL_HOST = "example.com";

export default {
  async fetch(request, env) {
    const url = new URL(request.url);
    const isLocal = env.DEV === "1" || url.hostname === "localhost" || url.hostname === "127.0.0.1";
    if (!isLocal && (url.hostname !== CANONICAL_HOST || url.protocol !== "https:")) {
      url.hostname = CANONICAL_HOST;
      url.protocol = "https:";
      url.port = "";
      return Response.redirect(url.toString(), 301);
    }
    return env.ASSETS.fetch(request);
  },
};
