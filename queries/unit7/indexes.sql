-- Reports A and C
CREATE INDEX idx_plays_user_time  ON plays (user_id, played_at) INCLUDE (track_id);

-- Report B
CREATE INDEX idx_plays_time_cover ON plays (played_at) INCLUDE (user_id, play_duration_seconds);

--REPORT A
EXPLAIN (ANALYZE, BUFFERS)
SELECT s.song_id, s.title, COUNT(*) AS play_count
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
  AND  p.played_at >= '2025-01-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY s.song_id, s.title
ORDER  BY play_count DESC, s.song_id ASC
LIMIT  20;

--REPORT B

EXPLAIN (ANALYZE, BUFFERS)
SELECT a.account_id, a.name,
       ROUND(SUM(p.play_duration_seconds) / 60.0, 1) AS minutes
FROM   accounts a
JOIN   plays p ON p.user_id = a.account_id
WHERE  DATE(p.played_at) BETWEEN '2025-12-01' AND '2025-12-31'
GROUP  BY a.account_id, a.name
ORDER  BY minutes DESC NULLS LAST, a.account_id ASC
LIMIT  20;

--REPORT B WITH FIX

EXPLAIN (ANALYZE, BUFFERS)
SELECT a.account_id, a.name,
       ROUND(SUM(p.play_duration_seconds) / 60.0, 1) AS minutes
FROM   accounts a
JOIN   plays p ON p.user_id = a.account_id
WHERE  p.played_at >= '2025-12-01'
  AND  p.played_at <  '2026-01-01'
GROUP  BY a.account_id, a.name
ORDER  BY minutes DESC NULLS LAST, a.account_id ASC
LIMIT  20;

--REPORT C

EXPLAIN (ANALYZE, BUFFERS)
SELECT p.played_at, s.title
FROM   plays p
JOIN   songs s ON s.song_id = p.track_id
WHERE  p.user_id = 1
ORDER  BY p.played_at DESC
LIMIT  50;