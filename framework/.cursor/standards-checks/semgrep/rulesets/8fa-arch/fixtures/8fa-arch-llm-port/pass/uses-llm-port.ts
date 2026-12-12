// PASS: uses llm.invoke() through LLMPort — correct pattern
import type { LLMPort } from "../_core/llm.port.js";

export async function generateText(prompt: string, llm: LLMPort): Promise<string> {
  const result = await llm.invoke({
    messages: [{ role: "user", content: prompt }],
  });
  return result.choices[0]?.message?.content as string ?? "";
}
