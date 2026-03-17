export async function simulateNetwork<T>(
  data: T,
  options?: { minMs?: number; maxMs?: number }
): Promise<T> {
  const min = options?.minMs ?? 200;
  const max = options?.maxMs ?? 600;
  const delay = Math.random() * (max - min) + min;
  return new Promise((resolve) => setTimeout(() => resolve(data), delay));
}
