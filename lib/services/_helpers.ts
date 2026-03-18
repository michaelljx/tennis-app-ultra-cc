export async function simulateNetwork<T>(
  data: T,
  options?: { minMs?: number; maxMs?: number }
): Promise<T> {
  const min = options?.minMs ?? 200;
  const max = options?.maxMs ?? 600;
  const delay = Math.random() * (max - min) + min;
  return new Promise((resolve) => setTimeout(() => resolve(data), delay));
}

/**
 * Returns true when the app should use mock data instead of Supabase.
 * Reads USE_MOCK env var. Defaults to true (mock mode) when not set.
 */
export function isMockMode(): boolean {
  return process.env.USE_MOCK !== 'false';
}
