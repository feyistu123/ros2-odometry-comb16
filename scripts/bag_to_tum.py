import sqlite3, sys
from pathlib import Path
from rclpy.serialization import deserialize_message
from nav_msgs.msg import Odometry

bag_dir = Path(sys.argv[1])
out_path = Path(sys.argv[2])
db_files = sorted(bag_dir.glob("*.db3"))
if not db_files:
    raise SystemExit(f"No .db3 file in {bag_dir}")

conn = sqlite3.connect(str(db_files[0]))
cur = conn.cursor()
row = cur.execute("SELECT id FROM topics WHERE name = '/ov_msckf/odomimu'").fetchone()
if not row:
    raise SystemExit("Topic /ov_msckf/odomimu not found in bag")
topic_id = row[0]

rows = cur.execute(
    "SELECT data FROM messages WHERE topic_id = ? ORDER BY timestamp ASC",
    (topic_id,),
)

count = 0
with out_path.open("w") as f:
    for (data,) in rows:
        msg = deserialize_message(data, Odometry)
        t = msg.header.stamp.sec + msg.header.stamp.nanosec * 1e-9
        p = msg.pose.pose.position
        q = msg.pose.pose.orientation
        f.write(f"{t:.9f} {p.x:.6f} {p.y:.6f} {p.z:.6f} {q.x:.6f} {q.y:.6f} {q.z:.6f} {q.w:.6f}\n")
        count += 1

print(f"Wrote {count} clean poses -> {out_path}")
