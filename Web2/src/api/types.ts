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

export interface User {
  id: number;
  email: string;
  name: string;
  username: string | null;
  language: string;
  timezone: string;
  imageUrl: string | null;
  isActive: boolean;
  systemRole: 'user' | 'admin';
  group?: { id: number; name: string; role: 'leader' | 'member'; isPersonal?: boolean } | null;
  groupId?: number | null;
  groupRole?: string | null;
}

export interface Member {
  id: number;
  name: string;
  username: string | null;
  imageUrl: string | null;
  role: 'leader' | 'member';
  joinedAt: string;
}

export interface Group {
  groupCode?: string;
  isPersonal?: boolean;
  id: number;
  name: string;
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

export type MealName = 'breakfast' | 'lunch' | 'dinner';
export const MEAL_LABELS: Record<MealName,string>={breakfast:'sáng',lunch:'trưa',dinner:'tối'};
export const MEALS: MealName[] = ['breakfast', 'lunch', 'dinner'];

export interface MealPlan {
  id: number;
  date: string;
  plannedAt: string;
  mealName: MealName;
  recipe: { id: number; name: string } | null;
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

export interface Recipe {
  id: number;
  name: string;
  description: string;
  createdById: number;
  createdByName: string;
  ingredients: { foodId: number; foodName: string; unit: string; quantity: number | null }[];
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
  data: { fridgeItemId?: number; foodName?: string };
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
  actor: { id: number; email: string; name: string } | null;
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
