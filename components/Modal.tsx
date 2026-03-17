'use client';

import { X } from 'lucide-react';

interface ModalProps {
  isOpen: boolean;
  onClose: () => void;
  title: string;
  children: React.ReactNode;
}

export function Modal({ isOpen, onClose, title, children }: ModalProps) {
  if (!isOpen) return null;

  return (
    <div 
      className="fixed inset-0 z-[100] flex items-end sm:items-center justify-center bg-black/80 backdrop-blur-sm transition-opacity" 
      onClick={onClose}
    >
      <div 
        className="w-full sm:w-[400px] h-[70vh] sm:h-[600px] bg-surface rounded-t-[24px] sm:rounded-[24px] flex flex-col overflow-hidden animate-in slide-in-from-bottom-full sm:slide-in-from-bottom-0 sm:zoom-in-95 duration-200"
        onClick={e => e.stopPropagation()}
      >
        <div className="flex items-center justify-between p-4 border-b border-contrast/5 bg-surface sticky top-0 z-10">
          <h3 className="text-lg font-bold">{title}</h3>
          <button onClick={onClose} className="p-2 bg-contrast/5 rounded-full hover:bg-contrast/10 transition-colors">
            <X size={20} />
          </button>
        </div>
        <div className="flex-1 overflow-y-auto p-4 flex flex-col gap-4">
          {children}
        </div>
      </div>
    </div>
  );
}
