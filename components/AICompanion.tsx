'use client';

import { useState, useEffect, useCallback } from 'react';
import { MessageSquare, X, Send } from 'lucide-react';
import { cn } from '@/lib/utils';
import { useAppStore } from '@/lib/stores/app-store';
import { getAIGreeting, sendMessage as sendAIMessage } from '@/lib/services/ai';
import { getCurrentUser } from '@/lib/services/auth';
import type { AIMessage } from '@/types';

export function AICompanion({ hideFloatingButton = false }: { hideFloatingButton?: boolean }) {
  const { isAICompanionOpen, openAICompanion, closeAICompanion } = useAppStore();

  const [messages, setMessages] = useState<AIMessage[]>([]);
  const [input, setInput] = useState('');
  const [initialized, setInitialized] = useState(false);

  useEffect(() => {
    if (isAICompanionOpen && !initialized) {
      getCurrentUser().then((user) => {
        getAIGreeting(user.name).then((greeting) => {
          setMessages([greeting]);
          setInitialized(true);
        });
      });
    }
  }, [isAICompanionOpen, initialized]);

  const handleSend = useCallback(() => {
    if (!input.trim()) return;
    const userMsg: AIMessage = { role: 'user', content: input };
    setMessages((prev) => [...prev, userMsg]);
    setInput('');

    sendAIMessage(input).then((aiReply) => {
      setMessages((prev) => [...prev, aiReply]);
    });
  }, [input]);

  return (
    <>
      {/* Floating Button */}
      {!hideFloatingButton && (
        <button
          onClick={openAICompanion}
          className={cn(
            "fixed bottom-24 right-4 w-14 h-14 bg-black text-tennis-yellow rounded-full shadow-lg flex items-center justify-center transition-transform duration-300 hover:scale-105 z-40",
            isAICompanionOpen && "scale-0 opacity-0"
          )}
        >
          <MessageSquare size={24} />
        </button>
      )}

      {/* Chat Modal */}
      <div className={cn(
        "fixed inset-0 z-50 bg-black/50 backdrop-blur-sm transition-opacity duration-300 flex flex-col justify-end md:justify-end md:items-end",
        isAICompanionOpen ? "opacity-100 pointer-events-auto" : "opacity-0 pointer-events-none"
      )}>
        <div className={cn(
          "bg-surface w-full h-[80vh] rounded-t-[24px] flex flex-col transition-transform duration-300 border-t border-contrast/5",
          "md:w-[400px] md:h-full md:rounded-t-none md:rounded-l-[24px] md:border-t-0 md:border-l",
          isAICompanionOpen
            ? "translate-y-0 md:translate-y-0 md:translate-x-0"
            : "translate-y-full md:translate-y-0 md:translate-x-full"
        )}>
          {/* Header */}
          <div className="flex items-center justify-between p-4 border-b border-contrast/5">
            <div className="flex items-center gap-3">
              <div className="w-10 h-10 bg-premium rounded-full flex items-center justify-center text-base font-display font-bold text-xl">
                A
              </div>
              <div>
                <h3 className="font-bold text-sm">ACE Coach</h3>
                <p className="text-[10px] font-mono text-secondary uppercase">Online</p>
              </div>
            </div>
            <button onClick={closeAICompanion} className="w-8 h-8 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors">
              <X size={20} />
            </button>
          </div>

          {/* Messages */}
          <div className="flex-1 overflow-y-auto p-4 flex flex-col gap-4">
            {messages.map((msg, i) => (
              <div key={i} className={cn(
                "max-w-[80%] rounded-[14px] p-3 text-sm",
                msg.role === 'ai'
                  ? "bg-contrast/5 text-contrast self-start rounded-tl-sm"
                  : "bg-accent text-base self-end rounded-tr-sm"
              )}>
                {msg.content}
              </div>
            ))}
          </div>

          {/* Input */}
          <div className="p-4 border-t border-contrast/5 pb-safe">
            <div className="flex items-center gap-2 bg-contrast/5 rounded-full px-4 py-2">
              <input
                type="text"
                value={input}
                onChange={(e) => setInput(e.target.value)}
                onKeyDown={(e) => e.key === 'Enter' && handleSend()}
                placeholder="Ask ACE Coach..."
                className="flex-1 bg-transparent outline-none text-sm text-contrast placeholder:text-secondary"
              />
              <button
                onClick={handleSend}
                className="w-8 h-8 rounded-full bg-accent text-base flex items-center justify-center hover:bg-accent/90 transition-colors shrink-0"
              >
                <Send size={16} className="ml-0.5" />
              </button>
            </div>
          </div>
        </div>
      </div>
    </>
  );
}
