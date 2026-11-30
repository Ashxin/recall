# Key model

Which secrets exist in Recall, where each one lives, and who may use it.
Never put real values in this file.

| Key | Where it lives | Who may use it | Postgres role | Safe to expose? |
|---|---|---|---|---|
| Publishable key (sb_publishable_...) | NEXT_PUBLIC_SUPABASE_PUBLISHABLE_KEY in .env.local and Vercel | Browser and server | anon, or authenticated when a user is logged in | Yes, but only because grants and RLS protect the data |
| Secret key (sb_secret_...) | Not stored anywhere yet. Later: admin scripts on my machine and CI secrets only | Never a request path, never the browser, never a NEXT_PUBLIC_ variable | service_role (bypasses RLS) | No |
| Database password | Password manager. Typed only into CLI prompts | Me | none | No |
| Supabase CLI login token | The CLI's own local store on my machine | Me | none | No |
| AI provider keys (Groq, Gemini) | Server-only env vars | Server code only | none | No |
| Legacy anon and service_role keys | Not used. Long keys starting with eyJ are legacy | Nobody | anon, service_role | Do not use |

## Rules

1. The browser talks only to my Next.js server. The server talks to Supabase with the publishable key plus the user's session, so RLS applies on every request.
2. The secret key never appears in a request path.
3. A secret never gets the NEXT_PUBLIC_ prefix, because that copies it into the browser bundle.
4. If any secret leaks: rotate first, clean up second (runbook in Phase 9).
5. Proof: the RLS tests (step 2.6), a search of the built bundle for key prefixes (Phase 8), and gitleaks on every commit.