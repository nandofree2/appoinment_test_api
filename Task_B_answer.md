# Task B – Data & Performance

## 1. Indexing Strategy for Millions of Records

When dealing with millions of appointment records, indexing is critical for performance.

### Compound Indexes
We used a compound unique index:
```ruby
  index({ doctor_id: 1, start_time: 1, end_time: 1 }, unique: true)
```
- **Why**: This supports the most common query pattern: "Find appointments for this doctor in this time range".
- **Prefix Rule**: This index also effectively optimizes queries just on `doctor_id` or `doctor_id + start_time`.
- **Race Condition**: The `unique: true` constraint at the database level handles race conditions (double bookings) efficiently without application-level locking.

### Recommended Additional Indexes
- **`{ patient_id: 1, start_time: -1 }`**: To quickly retrieve a patient's history, most recent first.
- **`{ status_booking: 1, start_time: 1 }`**: If you need to find all "pending" or "cancelled" appointments (though sparse or partial indexes are better here if status is rarely not "confirmed").

### Partial Indexes
If we soft-delete or have many cancelled appointments we don't query often:
```ruby
  index({ doctor_id: 1, start_time: 1 }, partial_filter_expression: { status_booking: "confirmed" })
```
This reduces index size significantly.

---

## 2. Pagination Strategy

### Avoid `skip` / `offset`
Standard offset pagination (`skip(10000).limit(20)`) is **O(N)**. As data grows, skipping 1 million records becomes extremely slow because MongoDB must scan and discard them.

### Solution: Keyset (Cursor-Based) Pagination
Use a field like `_id` or `start_time` that is indexed and sortable.
- Query: `where(doctor_id: "D1", start_time: { "$gt": last_seen_start_time }).limit(20)`
- **Benefit**: **O(1)** (logarithmic with index) performance regardless of how deep you page.

---

## 3. Query Optimization

### Projection
Always select only necessary fields.
- `Appointment.only(:start_time, :end_time, :status_booking)`
- Reduces network bandwidth and memory definition in Rails.

### Covered Queries
Ensure the index contains *all* fields needed for the query.
- If we only need to check availability, an index on `{ doctor_id: 1, start_time: 1, end_time: 1 }` allows MongoDB to return the result directly from the index RAM without touching the slower documents on disk.

### Sharding (Horizontal Scaling)
If data exceeds single-server capacity (e.g., > 1TB or high write throughput):
- **Shard Key**: `doctor_id` is a good candidate if appointments are always queried by doctor. This groups all appointments for one doctor on the same shard, making queries efficient.
- **Monotonically Increasing Keys**: Avoid sharding on pure timestamps to prevent "hot chunks".

### Read Replicas
Offload heavy read operations (analytics, reporting) to secondary replicas using `read: :secondary_preferred` in Mongoid options.
