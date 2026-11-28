# Allen Scripts presence

Deploy this folder to your own Cloudflare account. No account credentials belong in the Roblox client or GitHub repository.

```powershell
cd services/presence
npx.cmd wrangler login
npx.cmd wrangler deploy
```

Set `ui/presence_config.lua` to the deployed HTTPS origin (without `/v1/presence`):

```lua
return {Endpoint="https://allen-script-users.YOUR-SUBDOMAIN.workers.dev"}
```

Re-execute the hub. Open Script Users and enable Show me online on two clients in the same server. Names should appear within 20 seconds. Turning sharing off sends a leave request; crashes or dropped leave requests expire within 75 seconds. Leaving a Roblox server removes that player immediately from other clients' local lists.

The service receives Roblox user ID, universe/place/server IDs and an ephemeral session token. Usernames come from Players in the current server. It returns only user IDs, never session tokens. Sharing defaults off and does not save a preference. Requests use HTTPS and back off on failure.

Presence is self-reported, not authenticated Roblox identity or proof of script ownership. Never use it for permissions, moderation, payments or trusted authentication. Configure Cloudflare rate limits before large public distribution and monitor account usage. The room has a 256-session bound and stale session cleanup.

Tests: `node --test core.test.mjs`.
