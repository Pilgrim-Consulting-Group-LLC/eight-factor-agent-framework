// FAIL: direct invokeLLM() call — violates ADR-007
import { invokeLLM } from "../_core/llm"; // ruleid: 8fa-arch-llm-port-usage

export async function generateText(prompt: string): Promise<string> {
  const result = await invokeLLM({  // ruleid: 8fa-arch-llm-port-usage
    messages: [{ role: "user", content: prompt }],
  });
  return result.choices[0]?.message?.content as string ?? "";
}
