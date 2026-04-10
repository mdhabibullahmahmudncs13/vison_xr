import Dexie, { type Table } from 'dexie'

export interface ChatMessage {
  id?: number
  sessionId: string
  userId: string
  role: 'user' | 'assistant'
  content: string
  imageRef?: string
  language: 'bn' | 'en'
  createdAt: number
}

export interface QuizAttempt {
  id?: number
  userId: string
  subject: string
  difficulty: 'easy' | 'medium' | 'hard'
  score: number
  totalQuestions: number
  correctAnswers: number
  completedAt: number
}

export interface LearningProgress {
  userId_subject: string // Compound key: userId+subject
  userId: string
  subject: string
  xpEarned: number
  level: number
  accuracyRate: number
  lastActivity: number
}

export interface PendingImageRequest {
  id?: number
  imageData: string // base64
  message: string
  sessionId: string
  createdAt: number
  retriesCount: number
}

export interface PendingSyncItem {
  id?: number
  type: 'image' | 'quiz' | 'progress' | 'message'
  data: Record<string, any>
  createdAt: number
  synced: boolean
}

export class ShikkhaSathiDB extends Dexie {
  chatMessages!: Table<ChatMessage>
  quizAttempts!: Table<QuizAttempt>
  learningProgress!: Table<LearningProgress>
  pendingImageRequests!: Table<PendingImageRequest>
  pendingSyncQueue!: Table<PendingSyncItem>

  constructor() {
    super('shikkhasathi_db')
    this.version(1).stores({
      chatMessages: '++id, sessionId, [userId+createdAt]',
      quizAttempts: '++id, userId, [subject+completedAt]',
      learningProgress: 'userId_subject, userId',
      pendingImageRequests: '++id, sessionId, createdAt',
      pendingSyncQueue: '++id, type, [type+createdAt]'
    })
  }
}

export const db = new ShikkhaSathiDB()
