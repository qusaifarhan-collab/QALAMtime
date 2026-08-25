import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const corsHeaders = {
  "Access-Control-Allow-Origin": "*",
  "Access-Control-Allow-Methods": "POST, OPTIONS",
  "Access-Control-Allow-Headers": "Content-Type, Authorization, x-client-info, apikey",
};

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const body = await req.json();
    const userPrompt = body.prompt || body.question;

    if (!userPrompt) {
      throw new Error("لم يتم إرسال أي نص");
    }

    const groqApiKey = Deno.env.get("GROQ_API_KEY");
    if (!groqApiKey) {
      throw new Error("مفتاح GROQ_API_KEY غير مضاف في السيرفر");
    }

    // الاتصال بسيرفر Groq بدلاً من Google
    const response = await fetch("https://api.groq.com/openai/v1/chat/completions", {
      method: "POST",
      headers: {
        "Content-Type": "application/json",
        "Authorization": `Bearer ${groqApiKey}`,
      },
      body: JSON.stringify({
        model: "llama-3.1-8b-instant",
        messages: [
          { role: "system", content: "أنت مساعد أكاديمي وطبي ذكي تشرح لطلاب الطب باللغة العربية." },
          { role: "user", content: userPrompt }
        ],
      }),
    });

    const data = await response.json();

    if (data.error) {
      throw new Error(`Groq Error: ${data.error.message}`);
    }

    const reply = data.choices?.[0]?.message?.content ?? "لا توجد إجابة";

    return new Response(JSON.stringify({ reply }), {
      headers: { ...corsHeaders, "Content-Type": "application/json" },
      status: 200,
    });

  } catch (error: any) {
    return new Response(JSON.stringify({ reply: `❌ خطأ: ${error.message}` }), {
      status: 500,
      headers: { ...corsHeaders, "Content-Type": "application/json" },
    });
  }
});