import os
import math
from PIL import Image, ImageDraw, ImageFilter

def create_person_food_basket_icon(size=1024):
    render_size = size * 2
    
    # 1. Emerald Teal Gradient Background
    bg = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    for y in range(render_size):
        for x in range(render_size):
            t = (y * 0.65 + x * 0.35) / render_size
            r = int(15 + (45 - 15) * t)
            g = int(118 + (212 - 118) * t)
            b = int(110 + (191 - 110) * t)
            bg.putpixel((x, y), (r, g, b, 255))
            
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
        [-int(render_size * 0.15), -int(render_size * 0.15), int(render_size * 0.75), int(render_size * 0.75)],
        fill=(255, 255, 255, 70)
    )
    highlight = highlight.filter(ImageFilter.GaussianBlur(radius=render_size * 0.14))
    icon = Image.composite(highlight, icon, mask)

    cx = render_size // 2
    cy = render_size // 2
    scale = render_size / 200.0

    # 3. Main Illustration: Person Giving Food Basket (شخص يقدم سلة غذائية)
    fg = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    fg_draw = ImageDraw.Draw(fg)

    # A. Person Silhouette / Figure in White & Light Silver
    # Head of the person (leaning gently forward in care)
    head_cx = cx
    head_cy = int(cy - 48 * scale)
    head_r = int(15 * scale)
    fg_draw.ellipse([head_cx - head_r, head_cy - head_r, head_cx + head_r, head_cy + head_r], fill=(255, 255, 255, 255))

    # Person Body / Torso
    torso_pts = [
        (cx - 24 * scale, cy - 28 * scale),
        (cx + 24 * scale, cy - 28 * scale),
        (cx + 20 * scale, cy - 6 * scale),
        (cx - 20 * scale, cy - 6 * scale),
    ]
    fg_draw.polygon(torso_pts, fill=(255, 255, 255, 255))

    # Person Outstretched Arms (holding the food basket forward)
    # Left Arm extending to hold the basket
    left_arm = [
        (cx - 24 * scale, cy - 26 * scale),
        (cx - 48 * scale, cy - 2 * scale),
        (cx - 36 * scale, cy + 10 * scale),
        (cx - 18 * scale, cy - 10 * scale),
    ]
    fg_draw.polygon(left_arm, fill=(255, 255, 255, 255))

    # Right Arm extending to hold the basket
    right_arm = [
        (cx + 24 * scale, cy - 26 * scale),
        (cx + 48 * scale, cy - 2 * scale),
        (cx + 36 * scale, cy + 10 * scale),
        (cx + 18 * scale, cy - 10 * scale),
    ]
    fg_draw.polygon(right_arm, fill=(255, 255, 255, 255))

    # B. The Food Basket / Charity Box (السلة الغذائية / صندوق الخير)
    # Basket Body
    basket_y = int(cy + 4 * scale)
    basket_w = int(46 * scale)
    basket_h = int(28 * scale)
    
    basket_pts = [
        (cx - basket_w, basket_y),
        (cx + basket_w, basket_y),
        (cx + int(basket_w * 0.78), basket_y + basket_h),
        (cx - int(basket_w * 0.78), basket_y + basket_h),
    ]
    # Warm Golden Amber Weave Color for the Food Basket
    fg_draw.polygon(basket_pts, fill=(251, 191, 36, 255))

    # Basket Rim
    fg_draw.rounded_rectangle(
        [cx - basket_w - 4*scale, basket_y - 4*scale, cx + basket_w + 4*scale, basket_y + 3*scale],
        radius=int(3*scale),
        fill=(245, 158, 11, 255)
    )

    # Basket Weave Lines
    for i in range(-2, 3):
        x_off = i * int(14 * scale)
        fg_draw.line(
            [(cx + x_off, basket_y + 2*scale), (cx + int(x_off * 0.8), basket_y + basket_h - 2*scale)],
            fill=(217, 119, 6, 255),
            width=int(2*scale)
        )
    fg_draw.line(
        [(cx - int(basket_w*0.88), basket_y + int(basket_h*0.5)), (cx + int(basket_w*0.88), basket_y + int(basket_h*0.5))],
        fill=(217, 119, 6, 255),
        width=int(2*scale)
    )

    # C. Food Items Emerging from the Basket (الخيرات والمواد الغذائية)
    # 1. Bread Loaf / Golden Grain
    fg_draw.ellipse(
        [cx - 36 * scale, basket_y - 20 * scale, cx - 10 * scale, basket_y + 4 * scale],
        fill=(254, 240, 138, 255)
    )
    # 2. Wholesome Apple / Fruit (Coral Red)
    fg_draw.ellipse(
        [cx + 10 * scale, basket_y - 18 * scale, cx + 34 * scale, basket_y + 4 * scale],
        fill=(244, 63, 94, 255)
    )
    # Fruit leaf
    fg_draw.ellipse(
        [cx + 22 * scale, basket_y - 24 * scale, cx + 30 * scale, basket_y - 16 * scale],
        fill=(16, 185, 129, 255)
    )

    # 3. Central Glowing Charity Heart rising from the food basket
    h_cx = cx
    h_cy = basket_y - int(12 * scale)
    h_scale = scale * 1.05
    
    heart_pts = []
    steps = 180
    for i in range(steps):
        t = i * (2.0 * math.pi / steps)
        x = 16 * (math.sin(t) ** 3)
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        heart_pts.append((h_cx + x * h_scale, h_cy + y * h_scale))
    
    fg_draw.polygon(heart_pts, fill=(255, 255, 255, 255))
    
    # Inner heart pulse
    inner_h = []
    for (px, py) in heart_pts:
        inner_h.append((h_cx + (px - h_cx) * 0.65, h_cy + (py - h_cy) * 0.65))
    fg_draw.polygon(inner_h, fill=(255, 94, 98, 255))

    # D. Golden Star / Sparkle above person
    st_cx = cx
    st_cy = int(cy - 68 * scale)
    st_r = int(7 * scale)
    star_pts = []
    for i in range(8):
        angle = i * (math.pi / 4.0)
        r = st_r if (i % 2 == 0) else (st_r * 0.3)
        star_pts.append((st_cx + r * math.cos(angle), st_cy + r * math.sin(angle)))
    fg_draw.polygon(star_pts, fill=(251, 191, 36, 255))

    # Apply soft shadow
    fg_shadow = fg.filter(ImageFilter.GaussianBlur(radius=int(3 * scale)))
    icon = Image.alpha_composite(icon, fg_shadow)
    icon = Image.alpha_composite(icon, fg)

    final_icon = icon.resize((size, size), Image.Resampling.LANCZOS)
    return final_icon

def export_all():
    project_root = r"c:\Users\Eng.AL-Khder\Desktop\mypro\CharityPlatform.Mobile"
    res_dir = os.path.join(project_root, "android", "app", "src", "main", "res")
    icons_dir = os.path.join(project_root, "assets", "icons")
    os.makedirs(icons_dir, exist_ok=True)
    
    print("Generating Food Aid Basket Launcher Icon (شخص يقدم سلة غذائية)...")
    master = create_person_food_basket_icon(1024)
    
    # Save master icon
    master_path = os.path.join(icons_dir, "app_icon_1024.png")
    master.save(master_path, "PNG")
    print(f"Saved: {master_path}")
    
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

    # Also update drawable foreground
    drawable_dir = os.path.join(res_dir, "drawable")
    os.makedirs(drawable_dir, exist_ok=True)
    fg_resized = master.resize((512, 512), Image.Resampling.LANCZOS)
    fg_resized.save(os.path.join(drawable_dir, "ic_launcher_foreground.png"), "PNG")

if __name__ == "__main__":
    export_all()
