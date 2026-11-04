# waits until Studio answers a ping (up to ~90 s)
cd ~/RobloxProjects/DragonRollBrainrots
for i in $(seq 1 18); do
  python3 -c "
import sys; sys.path.insert(0,'tools')
from push import luau
r = luau('return \"pong\"')
sys.exit(0 if 'pong' in r else 1)" 2>/dev/null && { echo "studio ready after ${i}x5s"; exit 0; }
  sleep 5
done
echo "studio not answering"; exit 1
