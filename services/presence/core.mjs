export const TTL = 75_000;
export function validate(value) {
  if (!value || !Number.isSafeInteger(value.gameId) || value.gameId <= 0 ||
      !Number.isSafeInteger(value.placeId) || value.placeId <= 0 ||
      !Number.isSafeInteger(value.userId) || value.userId <= 0 ||
      typeof value.jobId !== 'string' || !/^[a-zA-Z0-9-]{1,100}$/.test(value.jobId) ||
      typeof value.session !== 'string' || !/^[a-zA-Z0-9-]{20,100}$/.test(value.session) ||
      !['heartbeat', 'leave'].includes(value.action)) return false;
  return true;
}
export function update(rows, input, now) {
  const live = rows.filter(row => row.expires > now && row.session !== input.session);
  if (input.action === 'heartbeat') {
    if (live.length >= 256) throw new Error('Room is full');
    live.push({session: input.session, userId: input.userId, expires: now + TTL});
  }
  return live;
}
export function users(rows) {
  return [...new Set(rows.map(row => row.userId))].sort((a,b) => a-b);
}
