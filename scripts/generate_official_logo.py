import os
import math
from PIL import Image, ImageDraw, ImageFilter

def create_exact_user_provided_logo(size=1024, on_squircle=True):
    render_size = size * 2
    
    if on_squircle:
        # Subtle clean background (clean white or soft glass with subtle shadow, or emerald gradient)
        bg = Image.new("RGBA", (render_size, render_size), (255, 255, 255, 255))
        
        # Soft ambient squircle border or rounded card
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
        
        # Soft rim stroke
        rim = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
        rim_draw = ImageDraw.Draw(rim)
        rim_draw.rounded_rectangle(
            [margin, margin, render_size - margin, render_size - margin],
            radius=radius,
            outline=(226, 232, 240, 255),
            width=int(render_size * 0.015)
        )
        icon = Image.alpha_composite(icon, rim)
    else:
        icon = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))

    cx = render_size // 2
    cy = render_size // 2
    scale = render_size / 200.0

    fg = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(fg)

    # 1. Two Emerald Green Caring Hands (الكفين الأخضرين الحاضنين)
    # Green Palette: #059669 / #10B981 / #0D9488
    hand_green = (16, 185, 129, 255) # Emerald Green
    
    # Left Hand
    l_hand_pts = [
        (cx - 72 * scale, cy - 35 * scale),
        (cx - 70 * scale, cy + 25 * scale),
        (cx - 38 * scale, cy + 65 * scale),
        (cx - 12 * scale, cy + 70 * scale),
        (cx - 12 * scale, cy + 85 * scale),
        (cx - 26 * scale, cy + 85 * scale),
        (cx - 26 * scale, cy + 70 * scale),
        (cx - 48 * scale, cy + 62 * scale),
        (cx - 82 * scale, cy + 25 * scale),
        (cx - 84 * scale, cy - 35 * scale),
        (cx - 78 * scale, cy - 40 * scale),
    ]
    # Smooth curved left hand
    fg_draw.polygon(l_hand_pts, fill=hand_green)
    # Left inner palm finger
    l_inner_finger = [
        (cx - 60 * scale, cy - 5 * scale),
        (cx - 58 * scale, cy + 25 * scale),
        (cx - 35 * scale, cy + 50 * scale),
        (cx - 45 * scale, cy + 42 * scale),
        (cx - 68 * scale, cy + 18 * scale),
        (cx - 70 * scale, cy - 5 * scale),
    ]
    fg_draw.polygon(l_inner_finger, fill=hand_green)

    # Right Hand
    r_hand_pts = [
        (cx + 72 * scale, cy - 35 * scale),
        (cx + 70 * scale, cy + 25 * scale),
        (cx + 38 * scale, cy + 65 * scale),
        (cx + 12 * scale, cy + 70 * scale),
        (cx + 12 * scale, cy + 85 * scale),
        (cx + 26 * scale, cy + 85 * scale),
        (cx + 26 * scale, cy + 70 * scale),
        (cx + 48 * scale, cy + 62 * scale),
        (cx + 82 * scale, cy + 25 * scale),
        (cx + 84 * scale, cy - 35 * scale),
        (cx + 78 * scale, cy - 40 * scale),
    ]
    fg_draw.polygon(r_hand_pts, fill=hand_green)
    # Right inner palm finger
    r_inner_finger = [
        (cx + 60 * scale, cy - 5 * scale),
        (cx + 58 * scale, cy + 25 * scale),
        (cx + 35 * scale, cy + 50 * scale),
        (cx + 45 * scale, cy + 42 * scale),
        (cx + 68 * scale, cy + 18 * scale),
        (cx + 70 * scale, cy - 5 * scale),
    ]
    fg_draw.polygon(r_inner_finger, fill=hand_green)

    # 2. Central Dual-Tone Heart (Left half Green, Right half Blue)
    h_cx = cx
    h_cy = cy - int(15 * scale)
    h_scale = scale * 1.65
    
    # Generate full heart polygon points
    steps = 240
    heart_pts = []
    for i in range(steps):
        t = i * (2.0 * math.pi / steps)
        x = 16 * (math.sin(t) ** 3)
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        heart_pts.append((h_cx + x * h_scale, h_cy + y * h_scale))

    # Mask for Left Half (Green) and Right Half (Blue)
    heart_layer = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    hl_draw = ImageDraw.Draw(heart_layer)
    hl_draw.polygon(heart_pts, fill=(255, 255, 255, 255))
    
    # Split colors
    green_color = (16, 185, 129, 255) # Left: #10B981
    blue_color = (2, 132, 199, 255)   # Right: #0284C7
    
    for y in range(int(h_cy - 40 * h_scale), int(h_cy + 30 * h_scale)):
        for x in range(int(h_cx - 30 * h_scale), int(h_cx + 30 * h_scale)):
            if 0 <= x < render_size and 0 <= y < render_size:
                if heart_layer.getpixel((x, y))[3] > 0:
                    if x < h_cx:
                        heart_layer.putpixel((x, y), green_color)
                    else:
                        heart_layer.putpixel((x, y), blue_color)

    # 3. White Wheat Ear / Sprout inside the Heart (السنبلة البيضاء)
    wheat_layer = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    w_draw = ImageDraw.Draw(wheat_layer)
    
    # Central stem
    stem_top = h_cy - int(24 * scale)
    stem_bottom = h_cy + int(24 * scale)
    w_draw.line([(cx, stem_top), (cx, stem_bottom)], fill=(255, 255, 255, 255), width=int(3 * scale))

    # Top grain seed
    w_draw.ellipse([cx - 4*scale, stem_top - 6*scale, cx + 4*scale, stem_top + 4*scale], fill=(255, 255, 255, 255))

    # Wheat leaves / grains on left and right pairs
    leaf_offsets = [
        (int(-16 * scale), int(10 * scale)),
        (int(-6 * scale), int(12 * scale)),
        (int(4 * scale), int(13 * scale)),
        (int(14 * scale), int(11 * scale)),
    ]
    
    for (ly, lw) in leaf_offsets:
        # Left leaf (angled up-left)
        w_draw.ellipse([cx - lw - 2*scale, h_cy + ly - 4*scale, cx - 2*scale, h_cy + ly + 4*scale], fill=(255, 255, 255, 255))
        # Right leaf (angled up-right)
        w_draw.ellipse([cx + 2*scale, h_cy + ly - 4*scale, cx + lw + 2*scale, h_cy + ly + 4*scale], fill=(255, 255, 255, 255))

    # Combine Heart and Wheat
    heart_with_wheat = Image.alpha_composite(heart_layer, wheat_layer)
    fg = Image.alpha_composite(fg, heart_with_wheat)

    # Soft ambient drop shadow for realism
    fg_shadow = fg.filter(ImageFilter.GaussianBlur(radius=int(3 * scale)))
    icon = Image.alpha_composite(icon, fg_shadow)
    icon = Image.alpha_composite(icon, fg)

    final_img = icon.resize((size, size), Image.Resampling.LANCZOS)
    return final_img

def export_all():
    project_root = r"c:\Users\Eng.AL-Khder\Desktop\mypro\CharityPlatform.Mobile"
    res_dir = os.path.join(project_root, "android", "app", "src", "main", "res")
    images_dir = os.path.join(project_root, "assets", "images")
    icons_dir = os.path.join(project_root, "assets", "icons")
    os.makedirs(images_dir, exist_ok=True)
    os.makedirs(icons_dir, exist_ok=True)
    
    print("Generating exact user-provided logo (Green/Blue Heart with Wheat & Green Caring Hands)...")
    
    # 1. Master Icon (1024x1024)
    master = create_exact_user_provided_logo(1024, on_squircle=True)
    master_path = os.path.join(icons_dir, "app_icon_1024.png")
    master.save(master_path, "PNG")
    print(f"Saved: {master_path}")
    
    # Also save to images
    master.save(os.path.join(images_dir, "official_charity_logo.png"), "PNG")
    
    # 2. Android Mipmap densities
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
        resized = master.resize((dim, dim), Image.Resampling.LANCZOS)
        resized.save(os.path.join(tdir, "ic_launcher.png"), "PNG")
        resized.save(os.path.join(tdir, "ic_launcher_round.png"), "PNG")
        print(f"Exported {folder}/ic_launcher.png ({dim}x{dim})")

    # 3. Transparent Foreground for Adaptive Icons
    fg_master = create_exact_user_provided_logo(512, on_squircle=False)
    drawable_dir = os.path.join(res_dir, "drawable")
    os.makedirs(drawable_dir, exist_ok=True)
    fg_master.save(os.path.join(drawable_dir, "ic_launcher_foreground.png"), "PNG")

if __name__ == "__main__":
    export_all()
