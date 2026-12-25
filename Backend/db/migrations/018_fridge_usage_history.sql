-- Preserve the item identifier even when a depleted fridge item is deleted.
ALTER TABLE stock_events
  ADD COLUMN fridge_item_id BIGINT,
  ADD COLUMN remaining_quantity NUMERIC(12, 3);

CREATE INDEX stock_events_fridge_usage_idx
  ON stock_events (group_id, fridge_item_id, occurred_at DESC, id DESC)
  WHERE type = 'consume' AND fridge_item_id IS NOT NULL;
