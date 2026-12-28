/** Kiểu dữ liệu theo DTO của backend. */

export interface Named {
  id: number;
  name: string;
}

export interface Paged {
  page: number;
  limit: number;
  total: number;
  totalPages: number;
}

export type GroupRole = 'leader' | 'member';

export interface User {
  id: number;
  email: string;
  name: string;
  username: string | null;
  language: string;
  timezone: string;
  imageUrl: string | null;
  isActive: boolean;
  emailVerified?: boolean;
  systemRole: 'user' | 'admin';
  createdAt?: string;
  group?: { id: number; name: string; role: GroupRole; isPersonal?: boolean } | null;
  groupId?: number | null;
  groupRole?: string | null;
}

export interface Member {
  id: number;
  name: string;
  username: string | null;
  imageUrl: string | null;
  role: GroupRole;
  joinedAt: string;
}

export interface Group {
  id: number;
  name: string;
  groupCode: string;
  isPersonal?: boolean;
  createdAt?: string;
  members: Member[];
}

export interface Food {
  id: number;
  name: string;
  imageUrl: string | null;
  category: Named;
  unit: Named;
}

export type Location = 'cool' | 'freezer' | 'other';
export const LOCATIONS: Record<Location, string> = { cool: 'Ngăn mát', freezer: 'Ngăn đông', other: 'Khác' };

export interface FridgeUsageEntry {
  quantity: number;
  remainingQuantity: number | null;
  unitName: string;
  occurredAt: string;
}

export interface FridgeItem {
  id: number;
  food: Food;
  quantity: number;
  useWithin: string;
  location: Location;
  note: string | null;
  version: number;
  status: 'fresh' | 'expiring' | 'expired';
  daysLeft: number;
  storedAt?: string;
  purchasedAt?: string | null;
  batchCode?: string | null;
  usageHistory?: FridgeUsageEntry[];
}

export interface FridgeSummary {
  total: number;
  expiring: number;
  expired: number;
}

export type ShoppingItemStatus = 'pending' | 'bought' | 'in_fridge';

export interface ShoppingItem {
  id: number;
  sessionId: number;
  food: Food;
  quantity: number;
  /** pending: cần mua · bought: đã mua, chưa nhập tủ · in_fridge: đã nhập tủ lạnh */
  status: ShoppingItemStatus;
  purchasedQuantity: number | null;
  purchasedAt: string | null;
  purchasedBy: { id: number; name: string } | null;
}

export interface ShoppingSession {
  id: number;
  name: string;
  note: string | null;
  createdAt: string;
  completedAt: string | null;
  assignedTo: { id: number; name: string; username: string } | null;
  items: ShoppingItem[];
  progress: { total: number; purchased: number; done: boolean };
}

export interface FoodRef {
  id: number;
  name: string;
  unit: string;
  imageUrl?: string | null;
}

export type MealPeriod = 'breakfast' | 'lunch' | 'dinner';
export type MealName = MealPeriod;
export const MEALS: MealPeriod[] = ['breakfast', 'lunch', 'dinner'];
export const MEAL_LABELS: Record<MealPeriod, string> = {
  breakfast: 'Sáng',
  lunch: 'Trưa',
  dinner: 'Tối',
};

export interface MealPlan {
  id: number;
  plannedAt: string;
  mealPeriod: MealPeriod;
  recipe: { id: number; name: string; cookingTimeMinutes?: number; servings?: number } | null;
  ingredients?: IngredientStatus[];
}

export interface IngredientStatus {
  food: FoodRef;
  requiredQuantity: number | null;
  availableQuantity: number;
  missingQuantity: number;
  enough: boolean;
  expiringSoon: boolean;
}

export interface RecipeStep {
  stepNumber: number;
  title: string;
  description: string;
}

export interface RecipeIngredient {
  foodId: number;
  foodName: string;
  unit: string;
  quantity: number | null;
  isMainIngredient?: boolean;
}

export interface Recipe {
  id: number;
  name: string;
  description: string;
  cookingTimeMinutes: number;
  servings: number;
  createdById: number;
  createdByName: string;
  ingredients: RecipeIngredient[];
  steps: RecipeStep[];
}

export interface RecipeSuggestion {
  recipe: Recipe;
  totalIngredients: number;
  availableIngredients: number;
  canCook: boolean;
  expiringIngredients: string[];
  missing: IngredientStatus[];
}

export interface Notification {
  id: number;
  type: string;
  title: string;
  body: string;
  data: { fridgeItemId?: number; foodName?: string; sessionId?: number; screen?: string; action?: string };
  read: boolean;
  createdAt: string;
}

export interface StatsReport {
  from: string;
  to: string;
  totals: Record<string, number>;
  wasteRate: number;
  shopping: { sessions: number; items: number; purchasedItems: number };
  byFood: { foodName: string; unit: string; category: string; purchased: number; added: number; consumed: number; discarded: number }[];
  byCategory: { category: string; inEvents: number; consumeEvents: number; discardEvents: number }[];
  daily: { date: string; inEvents: number; consumeEvents: number; discardEvents: number }[];
}

export interface StockEvent {
  id: number;
  type: string;
  foodName: string;
  unit: string;
  quantity: number;
  note: string | null;
  actor: { id: number; name: string } | null;
  occurredAt: string;
}

export interface AuditLog {
  id: number;
  action: string;
  entityType: string | null;
  entityId: number | null;
  occurredAt: string;
  source: string;
  metadata?: Record<string, unknown>;
  aiActionId?: number | null;
  actor: { id: number; email: string; name: string } | null;
}

export interface AdminAiActionLog {
  actionId: number;
  conversationId: number;
  tool: string;
  riskLevel: 'read' | 'write' | 'destructive';
  summary: string;
  arguments: Record<string, unknown>;
  status: string;
  dependsOn: number | null;
  resultCode: string | null;
  result: unknown;
  expiresAt: string | null;
  createdAt: string;
  decidedAt: string | null;
  executedAt: string | null;
  user: { id: number; email: string; name: string };
}

export interface AdminMonitoringData {
  days: number;
  generatedAt: string;
  system: {
    status: string;
    dbConnected: boolean;
    dbLatencyMs: number;
    nodeVersion: string;
    env: string;
    uptimeSeconds: number;
    memoryMb: { rss: number; heapUsed: number; heapTotal: number };
    ai: { configured: boolean; provider: string; model: string };
    push: { provider: string };
    expiryReminderDays: number;
  };
  users: {
    total: number;
    active: number;
    locked: number;
    verified: number;
    admins: number;
    newInPeriod: number;
  };
  groups: {
    total: number;
    family: number;
    personal: number;
    avgMembersPerFamily: number;
  };
  sessions: {
    activeAuthSessions: number;
  };
  activity: {
    totalAuditLogsInPeriod: number;
    bySource: { app: number; ai: number; system: number };
    topActions: { action: string; count: number }[];
    dailyAudit: { date: string; app: number; ai: number; system: number }[];
  };
  ai: {
    totalConversations: number;
    requestsInPeriod: number;
    inputTokensInPeriod: number;
    outputTokensInPeriod: number;
    dailyUsage: { date: string; requests: number; inputTokens: number; outputTokens: number }[];
    actionsByStatus: Record<string, number>;
    topTools: { tool: string; total: number; failed: number }[];
  };
  notifications: {
    totalInPeriod: number;
    byPushStatus: { pending: number; sent: number; failed: number; skipped: number };
    byType: { type: string; count: number }[];
    activeDevices: number;
  };
}

export interface AiConversation {
  id: number;
  title: string;
  updatedAt: string;
}

export interface AiMessage {
  id: number;
  role: 'user' | 'assistant' | 'tool';
  text: string;
  attachmentIds?: number[];
  toolCalls?: string[];
}

export interface AiAction {
  actionId: number;
  tool: string;
  riskLevel: 'read' | 'write' | 'destructive';
  summary: string;
  status: string;
  dependsOn: number | null;
  resultCode: string | null;
  expiresAt: string | null;
}

export interface AiSuggestion {
  id: number;
  type: string;
  title: string;
}

// ===== Thực đơn đặc biệt (skill diet) =====
export type DietVerdict = 'ok' | 'limit' | 'avoid';

export interface DietProfileBrief {
  code: string;
  name: string;
  kind: 'lifestyle' | 'medical';
  summary: string;
}

export interface DietProfile extends DietProfileBrief {
  indicators: { key: string; label: string; target: string; note?: string; source: string }[];
  /** Hướng dẫn chi tiết dạng markdown */
  guideline: string;
}

export interface FamilyDietMember {
  userId: number;
  name: string;
  username: string | null;
  role: string;
  profiles: { code: string; name: string }[];
  note: string | null;
}

export interface DietIssue {
  level: 'avoid' | 'limit';
  food?: string;
  inSteps?: boolean;
  keywords: string[];
  reason: string;
}

export interface DietRecipeEvaluation {
  recipe: { id: number; name: string; description: string };
  verdict: DietVerdict;
  byProfile: { code: string; name: string; verdict: DietVerdict; issues: DietIssue[]; prefers: string[] }[];
  prefers: string[];
  availability: { total: number; available: number; canCook: boolean };
}
