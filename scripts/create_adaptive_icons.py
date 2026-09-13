import os
import math
from PIL import Image, ImageDraw, ImageFilter

def create_exact_screenshot_icon(size=1024):
    render_size = size * 2
    img = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    
    # 1. Background Gradient exactly from the screenshot:
    # Deep Emerald Teal at top (#0F766E -> #0D9488) to Bright Cyan-Turquoise at bottom (#14B8A6 -> #2DD4BF)
    bg = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    for y in range(render_size):
        for x in range(render_size):
            t = (y * 0.7 + x * 0.3) / render_size
            r = int(15 + (45 - 15) * t)
            g = int(118 + (212 - 118) * t)
            b = int(110 + (191 - 110) * t)
            bg.putpixel((x, y), (r, g, b, 255))
            
    # Rounded squircle mask
    margin = int(render_size * 0.04)
    radius = int(render_size * 0.28)
    mask = Image.new("L", (render_size, render_size), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle(
        [margin, margin, render_size - margin, render_size - margin],
        radius=radius,
        fill=255
    )
    
    icon = Image.composite(bg, Image.new("RGBA", (render_size, render_size), (0,0,0,0)), mask)
    
    # 2. Glassmorphism Highlight
    highlight = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    hl_draw = ImageDraw.Draw(highlight)
    hl_draw.ellipse(
        [-int(render_size * 0.15), -int(render_size * 0.15), int(render_size * 0.75), int(render_size * 0.75)],
        fill=(255, 255, 255, 70)
    )
    highlight = highlight.filter(ImageFilter.GaussianBlur(radius=render_size * 0.14))
    icon = Image.composite(highlight, icon, mask)

    # 3. Center White volunteer_activism Icon
    cx = render_size // 2
    cy = render_size // 2
    scale = render_size / 200.0

    fg = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(fg)

    # Floating Heart
    h_cx = cx
    h_cy = cy - int(18 * scale)
    h_scale = scale * 1.6
    
    heart_pts = []
    steps = 180
    for i in range(steps):
        t = i * (2.0 * math.pi / steps)
        x = 16 * (math.sin(t) ** 3)
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        heart_pts.append((h_cx + x * h_scale, h_cy + y * h_scale))
    
    fg_draw.polygon(heart_pts, fill=(255, 255, 255, 255))

    # Open Caring Hand (Hand holding heart)
    hand_y = cy + int(18 * scale)
    hand_pts = [
        (cx - 54 * scale, hand_y - 10 * scale),
        (cx - 56 * scale, hand_y + 4 * scale),
        (cx - 38 * scale, hand_y + 22 * scale),
        (cx - 10 * scale, hand_y + 28 * scale),
        (cx + 36 * scale, hand_y + 28 * scale),
        (cx + 56 * scale, hand_y + 16 * scale),
        (cx + 58 * scale, hand_y + 6 * scale),
        (cx + 44 * scale, hand_y + 4 * scale),
        (cx + 26 * scale, hand_y + 14 * scale),
        (cx - 8 * scale, hand_y + 14 * scale),
        (cx - 34 * scale, hand_y + 4 * scale),
    ]
    fg_draw.polygon(hand_pts, fill=(255, 255, 255, 255))
    
    # Hand Sleeve / Wrist
    fg_draw.rounded_rectangle(
        [cx - 58 * scale, hand_y - 14 * scale, cx - 46 * scale, hand_y + 16 * scale],
        radius=int(5 * scale),
        fill=(255, 255, 255, 255)
    )

    # Soft ambient shadow for depth
    fg_shadow = fg.filter(ImageFilter.GaussianBlur(radius=int(3 * scale)))
    icon = Image.alpha_composite(icon, fg_shadow)
    icon = Image.alpha_composite(icon, fg)

    final_icon = icon.resize((size, size), Image.Resampling.LANCZOS)
    return final_icon

def create_foreground_only(size=512):
    render_size = size * 2
    fg = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(fg)
    
    cx = render_size // 2
    cy = render_size // 2
    scale = (render_size / 200.0) * 0.72 # scaled for Android adaptive icon safe zone
    
    # Floating Heart
    h_cx = cx
    h_cy = cy - int(18 * scale)
    h_scale = scale * 1.6
    
    heart_pts = []
    steps = 180
    for i in range(steps):
        t = i * (2.0 * math.pi / steps)
        x = 16 * (math.sin(t) ** 3)
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        heart_pts.append((h_cx + x * h_scale, h_cy + y * h_scale))
    
    fg_draw.polygon(heart_pts, fill=(255, 255, 255, 255))

    # Open Caring Hand
    hand_y = cy + int(18 * scale)
    hand_pts = [
        (cx - 54 * scale, hand_y - 10 * scale),
        (cx - 56 * scale, hand_y + 4 * scale),
        (cx - 38 * scale, hand_y + 22 * scale),
        (cx - 10 * scale, hand_y + 28 * scale),
        (cx + 36 * scale, hand_y + 28 * scale),
        (cx + 56 * scale, hand_y + 16 * scale),
        (cx + 58 * scale, hand_y + 6 * scale),
        (cx + 44 * scale, hand_y + 4 * scale),
        (cx + 26 * scale, hand_y + 14 * scale),
        (cx - 8 * scale, hand_y + 14 * scale),
        (cx - 34 * scale, hand_y + 4 * scale),
    ]
    fg_draw.polygon(hand_pts, fill=(255, 255, 255, 255))
    
    fg_draw.rounded_rectangle(
        [cx - 58 * scale, hand_y - 14 * scale, cx - 46 * scale, hand_y + 16 * scale],
        radius=int(5 * scale),
        fill=(255, 255, 255, 255)
    )

    final_fg = fg.resize((size, size), Image.Resampling.LANCZOS)
    return final_fg

def export_all():
    project_root = r"c:\Users\Eng.AL-Khder\Desktop\mypro\CharityPlatform.Mobile"
    res_dir = os.path.join(project_root, "android", "app", "src", "main", "res")
    assets_dir = os.path.join(project_root, "assets", "icons")
    os.makedirs(assets_dir, exist_ok=True)
    
    # 1. Master Icon (1024x1024)
    master = create_exact_screenshot_icon(1024)
    master.save(os.path.join(assets_dir, "app_icon_1024.png"), "PNG")
    
    # 2. Mipmap standard icons
    mipmaps = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    
    for folder, dim in mipmaps.items():
        tdir = os.path.join(res_dir, folder)
        os.makedirs(tdir, exist_ok=True)
        # ic_launcher.png
        resized = master.resize((dim, dim), Image.Resampling.LANCZOS)
        resized.save(os.path.join(tdir, "ic_launcher.png"), "PNG")
        # ic_launcher_round.png
        resized.save(os.path.join(tdir, "ic_launcher_round.png"), "PNG")
        
        # ic_launcher_foreground.png
        fg = create_foreground_only(int(dim * 2.25))
        fg.save(os.path.join(tdir, "ic_launcher_foreground.png"), "PNG")
        
        print(f"Generated {folder} icons ({dim}x{dim})")

    # 3. Create drawable foreground
    drawable_dir = os.path.join(res_dir, "drawable")
    os.makedirs(drawable_dir, exist_ok=True)
    fg_512 = create_foreground_only(512)
    fg_512.save(os.path.join(drawable_dir, "ic_launcher_foreground.png"), "PNG")
    print("Saved drawable/ic_launcher_foreground.png")

if __name__ == "__main__":
    export_all()
