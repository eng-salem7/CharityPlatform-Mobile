import os
import math
from PIL import Image, ImageDraw, ImageFilter

def create_first_volunteer_icon(size=1024):
    render_size = size * 2
    img = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    
    # 1. Background Gradient (Deep Teal -> Emerald -> Bright Turquoise)
    bg = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    for y in range(render_size):
        for x in range(render_size):
            t = (x + y) / (2.0 * render_size)
            r = int(15 + (20 - 15) * t)
            g = int(118 + (184 - 118) * t)
            b = int(110 + (166 - 110) * t)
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
    
    # 2. Glassmorphism Top-Left Highlight
    highlight = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    hl_draw = ImageDraw.Draw(highlight)
    hl_draw.ellipse(
        [-int(render_size * 0.1), -int(render_size * 0.1), int(render_size * 0.7), int(render_size * 0.7)],
        fill=(255, 255, 255, 65)
    )
    highlight = highlight.filter(ImageFilter.GaussianBlur(radius=render_size * 0.12))
    icon = Image.composite(highlight, icon, mask)

    # 3. Inner Aura Ring
    cx = render_size // 2
    cy = render_size // 2
    scale = render_size / 200.0

    glow_ring = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    gr_draw = ImageDraw.Draw(glow_ring)
    gr_r = int(72 * scale)
    gr_draw.ellipse([cx - gr_r, cy - gr_r, cx + gr_r, cy + gr_r], outline=(255, 255, 255, 45), width=int(2.5 * scale))
    icon = Image.alpha_composite(icon, glow_ring)

    # 4. Top-Right Golden Sparkle Badge (Exactly like in the first version)
    sp_cx = int(cx + 42 * scale)
    sp_cy = int(cy - 42 * scale)
    sp_r = int(14 * scale)

    badge_layer = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    b_draw = ImageDraw.Draw(badge_layer)
    b_draw.ellipse([sp_cx - sp_r, sp_cy - sp_r, sp_cx + sp_r, sp_cy + sp_r], fill=(251, 191, 36, 255))
    
    # Inner 4-point sparkle
    sparkle_pts = []
    for i in range(8):
        angle = i * (math.pi / 4.0)
        r = (sp_r * 0.7) if (i % 2 == 0) else (sp_r * 0.25)
        sparkle_pts.append((sp_cx + r * math.cos(angle), sp_cy + r * math.sin(angle)))
    b_draw.polygon(sparkle_pts, fill=(255, 255, 255, 255))
    
    icon = Image.alpha_composite(icon, badge_layer)

    # 5. Core White Giving Hand & Floating Heart (The exact first design)
    main_layer = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    m_draw = ImageDraw.Draw(main_layer)

    # Floating Heart
    h_cx = cx
    h_cy = cy - int(18 * scale)
    h_scale = scale * 1.55
    
    heart_pts = []
    steps = 180
    for i in range(steps):
        t = i * (2.0 * math.pi / steps)
        x = 16 * (math.sin(t) ** 3)
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        heart_pts.append((h_cx + x * h_scale, h_cy + y * h_scale))
    
    m_draw.polygon(heart_pts, fill=(255, 255, 255, 255))

    # Giving Hand Palm and Fingers
    hand_y = cy + int(18 * scale)
    hand_pts = [
        (cx - 52 * scale, hand_y - 8 * scale),
        (cx - 54 * scale, hand_y + 4 * scale),
        (cx - 36 * scale, hand_y + 20 * scale),
        (cx - 10 * scale, hand_y + 26 * scale),
        (cx + 34 * scale, hand_y + 26 * scale),
        (cx + 52 * scale, hand_y + 14 * scale),
        (cx + 54 * scale, hand_y + 6 * scale),
        (cx + 42 * scale, hand_y + 4 * scale),
        (cx + 25 * scale, hand_y + 12 * scale),
        (cx - 8 * scale, hand_y + 12 * scale),
        (cx - 32 * scale, hand_y + 4 * scale),
    ]
    m_draw.polygon(hand_pts, fill=(255, 255, 255, 255))
    
    # Wrist / Sleeve block
    m_draw.rounded_rectangle(
        [cx - 56 * scale, hand_y - 12 * scale, cx - 44 * scale, hand_y + 14 * scale],
        radius=int(4 * scale),
        fill=(255, 255, 255, 255)
    )

    # Soft subtle shadow on the white symbol
    main_shadow = main_layer.filter(ImageFilter.GaussianBlur(radius=int(2.5 * scale)))
    icon = Image.alpha_composite(icon, main_shadow)
    icon = Image.alpha_composite(icon, main_layer)

    final_icon = icon.resize((size, size), Image.Resampling.LANCZOS)
    return final_icon

def export_all_android_icons():
    project_root = r"c:\Users\Eng.AL-Khder\Desktop\mypro\CharityPlatform.Mobile"
    res_dir = os.path.join(project_root, "android", "app", "src", "main", "res")
    assets_icon_dir = os.path.join(project_root, "assets", "icons")
    os.makedirs(assets_icon_dir, exist_ok=True)
    
    print("Generating 1024x1024 Master Icon (Exact First Version)...")
    master = create_first_volunteer_icon(1024)
    master_path = os.path.join(assets_icon_dir, "app_icon_1024.png")
    master.save(master_path, "PNG")
    print(f"Saved master icon to: {master_path}")
    
    mipmaps = {
        "mipmap-mdpi": 48,
        "mipmap-hdpi": 72,
        "mipmap-xhdpi": 96,
        "mipmap-xxhdpi": 144,
        "mipmap-xxxhdpi": 192,
    }
    
    for folder, dim in mipmaps.items():
        target_dir = os.path.join(res_dir, folder)
        os.makedirs(target_dir, exist_ok=True)
        target_file = os.path.join(target_dir, "ic_launcher.png")
        resized = master.resize((dim, dim), Image.Resampling.LANCZOS)
        resized.save(target_file, "PNG")
        print(f"Updated {folder}/ic_launcher.png ({dim}x{dim})")

if __name__ == "__main__":
    export_all_android_icons()
