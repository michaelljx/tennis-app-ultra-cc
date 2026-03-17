import { simulateNetwork } from './_helpers';
import type { AIMessage } from '@/types';

export async function getAIGreeting(userName: string): Promise<AIMessage> {
  return simulateNetwork({
    role: 'ai' as const,
    content: `Hi ${userName}! I noticed your forehand topspin improved by 12% today. Want to review the footage or plan your next session?`,
  });
}

export async function sendMessage(message: string): Promise<AIMessage> {
  return simulateNetwork(
    {
      role: 'ai' as const,
      content: "That sounds like a great plan. I'll find some drills focusing on your footwork for the next session.",
    },
    { minMs: 500, maxMs: 1500 }
  );
}
