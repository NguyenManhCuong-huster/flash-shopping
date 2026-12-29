/** Template catalogue only. No stock quantities, expiry dates or purchases are created. */
export const STARTER_FOODS = [
  ['Gạo', 'Đồ khô', 'kg'],
  ['Mì ăn liền', 'Đồ khô', 'gói'],
  ['Thịt lợn', 'Thịt', 'kg'],
  ['Thịt bò', 'Thịt', 'kg'],
  ['Ức gà', 'Thịt', 'kg'],
  ['Cá hồi', 'Cá & hải sản', 'kg'],
  ['Tôm', 'Cá & hải sản', 'kg'],
  ['Trứng gà', 'Trứng & sữa', 'quả'],
  ['Sữa tươi', 'Trứng & sữa', 'lít'],
  ['Sữa chua', 'Trứng & sữa', 'hộp'],
  ['Rau muống', 'Rau củ', 'bó'],
  ['Cải xanh', 'Rau củ', 'bó'],
  ['Cà chua', 'Rau củ', 'kg'],
  ['Cà rốt', 'Rau củ', 'củ'],
  ['Khoai tây', 'Rau củ', 'kg'],
  ['Hành tây', 'Rau củ', 'củ'],
  ['Hành lá', 'Rau củ', 'bó'],
  ['Tỏi', 'Rau củ', 'củ'],
  ['Táo', 'Trái cây', 'kg'],
  ['Chuối', 'Trái cây', 'quả'],
  ['Cam', 'Trái cây', 'kg'],
  ['Nước mắm', 'Gia vị', 'chai'],
  ['Dầu ăn', 'Gia vị', 'chai'],
  ['Đậu phụ', 'Khác', 'cái'],
] as const;

export type StarterFood = readonly [string, string, string];

interface Dependencies {
  categories: () => Promise<{ name: string }[]>;
  units: () => Promise<{ name: string }[]>;
  find: (name: string, page: number) => Promise<{ foods: { name: string }[]; totalPages: number }>;
  create: (fields: Record<string, string>) => Promise<unknown>;
}

export interface ImportResult {
  created: string[];
  skipped: string[];
  failed: { name: string; message: string }[];
}

const norm = (s: string) => s.trim().toLocaleLowerCase('vi');

export async function importStarterFoods(
  selected: readonly StarterFood[],
  api: Dependencies,
  progress: (done: number, total: number) => void = () => {},
): Promise<ImportResult> {
  const [categories, units] = await Promise.all([api.categories(), api.units()]);
  const cats = new Set(categories.map((x) => norm(x.name)));
  const us = new Set(units.map((x) => norm(x.name)));
  const result: ImportResult = { created: [], skipped: [], failed: [] };

  for (const [index, [name, category, unit]] of selected.entries()) {
    try {
      if (!cats.has(norm(category)) || !us.has(norm(unit))) {
        throw new Error(`Thiếu danh mục "${category}" hoặc đơn vị "${unit}". Kiểm tra mục Quản trị.`);
      }
      let exists = false;
      for (let page = 1; ; page++) {
        const batch = await api.find(name, page);
        if (batch.foods.some((f) => norm(f.name) === norm(name))) {
          exists = true;
          break;
        }
        if (page >= batch.totalPages) break;
      }
      if (exists) {
        result.skipped.push(name);
      } else {
        await api.create({ name, foodCategoryName: category, unitName: unit });
        result.created.push(name);
      }
    } catch (e) {
      const error = e as { code?: string; message?: string; network?: boolean; status?: number };
      if (error.code === '00151') {
        result.skipped.push(name); // Another member added it concurrently.
      } else {
        result.failed.push({ name, message: error.message ?? 'Không thêm được' });
        if (error.network || error.status === 401 || error.status === 403) {
          for (const [remaining] of selected.slice(index + 1)) {
            result.failed.push({ name: remaining, message: 'Chưa xử lý; đã dừng sau lỗi kết nối/quyền truy cập.' });
          }
          progress(index + 1, selected.length);
          break;
        }
      }
    }
    progress(index + 1, selected.length);
  }
  return result;
}
