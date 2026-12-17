// 遊び心（オバケ退治）のセーブの接続先。
// Supabase の「Project Settings → API」（または Data API）にある
//   Project URL  → url
//   anon public キー（publishable key）→ anonKey
// を "" の中にはりつけてね。
// anon キーは公開してよいキー（セーブは RLS で本人しか読み書きできない）。
// service_role キー（secret key）は絶対に入れないこと。
// 空のままなら、セーブはこの端末だけになる。
window.ASOBI_SUPABASE = { url: "https://lspyqxojqbmcbtobjkau.supabase.co", anonKey: "sb_publishable_0N0z3vV3aAxDgXao1d1WVw_YCm4p456" };
