---
name: diet
description: Thực đơn đặc biệt cho người ăn chay và người có bệnh lý cần kiêng khem (tiểu đường, cao huyết áp, gout, mỡ máu cao). Dùng khi người dùng hỏi món ăn/thực đơn cho người ăn chay, người bệnh, hoặc khi lên kế hoạch bữa ăn cho gia đình có thành viên ăn kiêng.
---

# Skill: Thực đơn đặc biệt

Skill này cung cấp **hướng dẫn dinh dưỡng**, **chỉ số tham khảo** và **luật nguyên liệu** cho từng chế độ ăn.
Dữ liệu nằm trong thư mục `profiles/`: mỗi chế độ ăn có một file `.json` (chỉ số + luật, máy đọc được) và
một file `.md` (hướng dẫn chi tiết + thực đơn mẫu, người đọc được).

## Khi nào dùng

- Người dùng nói tới: ăn chay, thuần chay, ăn kiêng, tiểu đường / đường huyết, huyết áp cao, gout / axit uric, mỡ máu / cholesterol.
- Người dùng nhờ lên thực đơn / kế hoạch bữa ăn, gợi ý món, hoặc hỏi một món có hợp với ai đó không.
- Gia đình có thành viên đã khai báo chế độ ăn (xem bằng `get_family_diets`).

## Quy trình cho agent

1. **Xác định chế độ ăn cần áp dụng**
   - Gọi `get_family_diets` để biết thành viên nào theo chế độ nào.
   - Nếu người dùng nói rõ ("cho bố bị tiểu đường") thì dùng chế độ đó dù chưa khai báo.
   - Gọi `list_diet_profiles` nếu cần mã chế độ ăn. Chỉ dùng mã có trong danh sách.
2. **Đọc hướng dẫn** bằng `get_diet_guideline` trước khi tư vấn. Không tự bịa con số; chỉ dùng chỉ số trong hướng dẫn.
3. **Chọn món**
   - `suggest_diet_recipes` để lấy công thức của gia đình phù hợp (kèm tình trạng nguyên liệu trong tủ lạnh).
   - `check_recipe_diet` để kiểm tra một món cụ thể.
   - Khi cần món mới, đề xuất theo phần "Thực đơn mẫu" và "Nên ăn" của hướng dẫn; có thể đề xuất `create_recipe`.
4. **Nhiều chế độ cùng lúc** (vd: một người vừa tiểu đường vừa cao huyết áp, hoặc cả nhà nấu chung): áp dụng
   **luật chặt nhất**. Món bị "tránh" ở bất kỳ chế độ nào thì không đưa vào thực đơn chung; gợi ý tách phần
   (nấu riêng / nêm riêng) nếu phù hợp.
5. **Trình bày**: nêu lý do ngắn gọn cho từng lựa chọn (vd "ít muối, hợp người huyết áp cao"), số lượng kèm đơn vị.

## Mức đánh giá

| Mức     | Ý nghĩa                                                           |
|---------|-------------------------------------------------------------------|
| `avoid` | Không phù hợp - không đưa vào thực đơn của người theo chế độ này |
| `limit` | Dùng được nhưng hạn chế lượng / tần suất, hoặc cần điều chỉnh    |
| `ok`    | Không phát hiện nguyên liệu cần lưu ý                             |
| `prefer`| Có nguyên liệu được khuyến khích (điểm cộng)                      |

Đánh giá dựa trên **tên và danh mục nguyên liệu** (và từ khóa trong cách nấu), **không tính được lượng dinh dưỡng**.
Nguyên liệu có tên lạ có thể không được nhận ra - khi nghi ngờ, hỏi lại người dùng.

## An toàn - bắt buộc

- Đây là **thông tin dinh dưỡng tham khảo chung**, không thay thế chỉ định của bác sĩ / chuyên gia dinh dưỡng.
  Khi tư vấn cho người bệnh, luôn nhắc một câu ngắn về điều này.
- Không chẩn đoán bệnh, không đề xuất / thay đổi liều thuốc, không đặt mục tiêu chỉ số xét nghiệm riêng cho người dùng.
- Bệnh không có trong danh sách (suy thận, bệnh gan, dị ứng nặng, phụ nữ mang thai, trẻ nhỏ...) hoặc người có
  nhiều bệnh nặng: chỉ đưa lời khuyên chung và khuyên hỏi bác sĩ.
- Dấu hiệu nguy hiểm (đường huyết rất thấp/cao, huyết áp rất cao kèm đau đầu, đau ngực, khó thở...): khuyên đi khám
  hoặc gọi cấp cứu 115 ngay, không tư vấn thực đơn.
- Thông tin chế độ ăn / bệnh của thành viên là dữ liệu nhạy cảm: chỉ dùng để gợi ý món, không nhắc lại khi không cần.
