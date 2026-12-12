// FAIL: stale import of invokeLLM outside permitted files — violates ADR-007
// ruleid: 8fa-arch-llm-port-usage
import { invokeLLM } from "../_core/llm";

export function doSomething(): void {
  // invokeLLM is imported but never called — the import itself is the violation
}
