# japan_metro_animated.star
# Tidbyt Starlark app: Japan Metro status with sliding train animation

load("lib/animation.star", "animate_slide")
load("lib/tidbyt.star", "PixelCanvas")

# Reuse secret from community repo
api_key = secrets.get("JAPAN_METRO_API_KEY")

# Configurable parameters
metro_line = args.get("line", "Yamanote")
refresh_interval = args.get("refresh_interval", 5 * 60)

# Train icon (8x8 pixel sprite)
TRAIN_ICON = [
    "00011000",
    "00111100",
    "01111110",
    "11111111",
    "11111111",
    "01111110",
    "00111100",
    "00011000"
]

def fetch_metro_status(line):
    """Fetch current metro status using API."""
    url = "https://api.japanmetro.example.com/status?line=" + line
    headers = {"Authorization": f"Bearer {api_key}"}

    response = http.get(url, headers=headers)
    if response.status_code != 200:
        return {"status": "Unknown", "delay": 0}
    
    data = response.json()
    return {
        "status": data["status"],
        "delay": data.get("delay", 0)
    }

def draw_schedule(canvas, status_data):
    """Draw the metro status schedule."""
    # Background
    canvas.rect(0, 0, 64, 64, color="#000000")
    
    # Line name
    canvas.text(metro_line, x=2, y=0, size=8, color="#FFFFFF")
    
    # Status color
    if status_data["status"] == "Normal":
        color = "#00FF00"
    elif status_data["status"] == "Delayed":
        color = "#FFAA00"
    else:
        color = "#FF0000"

    canvas.text(status_data["status"], x=2, y=16, size=6, color=color)
    return canvas

def draw_train(canvas, x_pos):
    """Draw the train sprite at a given x position."""
    for y, row in enumerate(TRAIN_ICON):
        for x, pixel in enumerate(row):
            if pixel == "1":
                canvas.pixel(x + x_pos, y + 48, color="#FFFFFF")
    return canvas

def main():
    canvas = PixelCanvas(64, 64)
    status_data = fetch_metro_status(metro_line)
    
    # Slide animation: 0 → show → 64
    for frame in range(-8, 64 + 8, 2):
        frame_canvas = canvas.copy()
        # Draw schedule (static)
        frame_canvas = draw_schedule(frame_canvas, status_data)
        # Animate train sliding in/out
        frame_canvas = draw_train(frame_canvas, frame)
        yield frame_canvas  # yields each frame to Tidbyt
