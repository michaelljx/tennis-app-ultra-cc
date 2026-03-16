'use client';

import { useState, useEffect } from 'react';
import { MessageSquare, X, Send } from 'lucide-react';
import { cn } from '@/lib/utils';
import Image from 'next/image';

export function AICompanion({ hideFloatingButton = false }: { hideFloatingButton?: boolean }) {
  const [isOpen, setIsOpen] = useState(false);

  useEffect(() => {
    const handleOpen = () => setIsOpen(true);
    window.addEventListener('open-ai-companion', handleOpen);
    return () => window.removeEventListener('open-ai-companion', handleOpen);
  }, []);

  const [messages, setMessages] = useState([
    { role: 'ai', content: 'Hi Michael! I noticed your forehand topspin improved by 12% today. Want to review the footage or plan your next session?' }
  ]);
  const [input, setInput] = useState('');

  const handleSend = () => {
    if (!input.trim()) return;
    setMessages([...messages, { role: 'user', content: input }]);
    setInput('');
    // Mock AI response
    setTimeout(() => {
      setMessages(prev => [...prev, { role: 'ai', content: "That sounds like a great plan. I'll find some drills focusing on your footwork for the next session." }]);
    }, 1000);
  };

  return (
    <>
      {/* Floating Button */}
      {!hideFloatingButton && (
        <button
          onClick={() => setIsOpen(true)}
          className={cn(
            "fixed bottom-24 right-4 w-14 h-14 bg-black text-tennis-yellow rounded-full shadow-lg flex items-center justify-center transition-transform duration-300 hover:scale-105 z-40",
            isOpen && "scale-0 opacity-0"
          )}
        >
          <MessageSquare size={24} />
        </button>
      )}

      {/* Chat Modal */}
      <div className={cn(
        "fixed inset-0 z-50 bg-black/50 backdrop-blur-sm transition-opacity duration-300 flex flex-col justify-end",
        isOpen ? "opacity-100 pointer-events-auto" : "opacity-0 pointer-events-none"
      )}>
        <div className={cn(
          "bg-surface w-full h-[80vh] rounded-t-[24px] flex flex-col transition-transform duration-300 border-t border-contrast/5",
          isOpen ? "translate-y-0" : "translate-y-full"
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
            <button onClick={() => setIsOpen(false)} className="w-8 h-8 rounded-full bg-contrast/5 flex items-center justify-center hover:bg-contrast/10 transition-colors">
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
