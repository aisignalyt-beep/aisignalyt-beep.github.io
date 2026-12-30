# DreamMotion AI — remaining owner steps (phone, free)
1. Supabase project dreammotion-ai > SQL Editor: paste schema.sql, Run.
2. Authentication > Providers > Google: enable. Needs Google Cloud OAuth Client ID/Secret;
   authorized redirect URI = https://<project-ref>.supabase.co/auth/v1/callback
3. Authentication > URL Configuration: Site URL https://aisignalyt-beep.github.io/dreammotion/
   Redirect URLs: https://aisignalyt-beep.github.io/dreammotion/**
4. Project Settings > API: copy Project URL + anon/publishable key into config.js
   (anon key is publishable; NEVER service_role key / DB password).
5. Video engine: no truly-free production text-to-video API found 2026-12-30
   (Hugging Face free inference credits removed; ZeroGPU Space = 5 min/day quota,
   account must be 30+ days). Until an engine is connected, Generate queues the
   prompt in history and reserves 1 credit — no fake video.
