import { serve } from "https://deno.land/std@0.168.0/http/server.ts";

const corsHeaders = {
  'Access-Control-Allow-Origin': '*',
  'Access-Control-Allow-Headers': 'authorization, x-client-info, apikey, content-type',
};

serve(async (req) => {
  if (req.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const { prompt } = await req.json();
    const apiKey = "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";

    // 1. جلب قائمة النماذج الفعالة في حسابك من Groq
    const modelsRes = await fetch('https://api.groq.com/openai/v1/models', {
      headers: { 'Authorization': `Bearer ${apiKey}` },
    });
    const modelsData = await modelsRes.json();

    const availableModel = modelsData.data?.find((m: any) =>
      !m.id.includes('whisper') && !m.id.includes('embed')
    )?.id || 'llama-3.1-8b-instant';

    // 2. توجيه ذكي يتكيف مع لغة المستخدم تلقائياً
    const response = await fetch('https://api.groq.com/openai/v1/chat/completions', {
      method: 'POST',
      headers: {
        'Authorization': `Bearer ${apiKey}`,
        'Content-Type': 'application/json',
      },
      body: JSON.stringify({
        model: availableModel,
        messages: [
          {
            role: 'system',
            content: 'You are "QALAM AI", a professional medical academic assistant. Always detect the language of the user prompt and respond strictly in the same language. If the question is in English, reply in English. If it is in Arabic, reply in Arabic with proper medical terminology.'
          },
          { role: 'user', content: prompt }
        ]
      }),
    });

    const data = await response.json();
    const reply = data.choices?.[0]?.message?.content || "No response received.";

    return new Response(JSON.stringify({ reply }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 200,
    });

  } catch (error) {
    return new Response(JSON.stringify({ reply: `خطأ: ${error.message}` }), {
      headers: { ...corsHeaders, 'Content-Type': 'application/json' },
      status: 500,
    });
  }
});