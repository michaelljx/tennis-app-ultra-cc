import { create } from 'zustand';

interface AppStore {
  isAICompanionOpen: boolean;
  openAICompanion: () => void;
  closeAICompanion: () => void;
}

export const useAppStore = create<AppStore>((set) => ({
  isAICompanionOpen: false,
  openAICompanion: () => set({ isAICompanionOpen: true }),
  closeAICompanion: () => set({ isAICompanionOpen: false }),
}));
