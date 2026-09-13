import os
import math
from PIL import Image, ImageDraw, ImageFilter

def render_3d_luxury_charity_image(size=1024):
    render_size = size * 2
    
    # 1. Premium 3D Beveled Squircle Canvas
    canvas = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    
    # Base 3D Radial & Linear Emerald Gradient
    # Center glow: #14B8A6 (20, 184, 166), Mid: #0D9488 (13, 148, 136), Edge: #042F2E (4, 47, 46)
    bg = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    cx, cy = render_size // 2, render_size // 2
    max_r = math.sqrt(2) * (render_size / 2.0)
    
    for y in range(render_size):
        for x in range(render_size):
            # Radial distance from slightly top-left
            dx = x - (render_size * 0.42)
            dy = y - (render_size * 0.38)
            r_dist = math.sqrt(dx*dx + dy*dy) / max_r
            
            # Linear factor
            l_factor = (x + y) / (2.0 * render_size)
            
            factor = (r_dist * 0.7 + l_factor * 0.3)
            factor = max(0.0, min(1.0, factor))
            
            if factor < 0.35:
                t = factor / 0.35
                r = int(20 + (13 - 20) * t)
                g = int(184 + (148 - 184) * t)
                b = int(166 + (136 - 166) * t)
            else:
                t = (factor - 0.35) / 0.65
                r = int(13 + (4 - 13) * t)
                g = int(148 + (35 - 148) * t)
                b = int(136 + (38 - 136) * t)
            bg.putpixel((x, y), (r, g, b, 255))
            
    # Rounded Squircle Mask with 3D Beveled edge
    margin = int(render_size * 0.035)
    radius = int(render_size * 0.28)
    mask = Image.new("L", (render_size, render_size), 0)
    mask_draw = ImageDraw.Draw(mask)
    mask_draw.rounded_rectangle(
        [margin, margin, render_size - margin, render_size - margin],
        radius=radius,
        fill=255
    )
    
    icon = Image.composite(bg, Image.new("RGBA", (render_size, render_size), (0,0,0,0)), mask)
    
    # 2. 3D Glass Surface Highlights (Curved Gloss Reflection)
    glass = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    g_draw = ImageDraw.Draw(glass)
    
    # Top curved gloss sweep
    g_draw.ellipse(
        [-int(render_size * 0.3), -int(render_size * 0.4), int(render_size * 1.3), int(render_size * 0.65)],
        fill=(255, 255, 255, 55)
    )
    glass = glass.filter(ImageFilter.GaussianBlur(radius=render_size * 0.08))
    icon = Image.composite(glass, icon, mask)

    # Beveled Rim Light (Inner stroke)
    rim = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    rim_draw = ImageDraw.Draw(rim)
    rim_draw.rounded_rectangle(
        [margin + 4, margin + 4, render_size - margin - 4, render_size - margin - 4],
        radius=radius - 4,
        outline=(255, 255, 255, 75),
        width=int(render_size * 0.012)
    )
    icon = Image.alpha_composite(icon, rim)

    scale = render_size / 200.0

    # 3. Volumetric Heart Radiance Glow
    heart_glow = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    hg_draw = ImageDraw.Draw(heart_glow)
    h_glow_r = int(55 * scale)
    hg_draw.ellipse(
        [cx - h_glow_r, cy - int(10 * scale) - h_glow_r, cx + h_glow_r, cy - int(10 * scale) + h_glow_r],
        fill=(255, 94, 98, 120)
    )
    heart_glow = heart_glow.filter(ImageFilter.GaussianBlur(radius=int(18 * scale)))
    icon = Image.alpha_composite(icon, heart_glow)

    # 4. Realistic 3D Glowing Crystal Heart
    heart_layer = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    h_draw = ImageDraw.Draw(heart_layer)
    
    h_cx = cx
    h_cy = cy - int(12 * scale)
    h_scale = scale * 1.45
    
    heart_pts = []
    steps = 240
    for i in range(steps):
        t = i * (2.0 * math.pi / steps)
        x = 16 * (math.sin(t) ** 3)
        y = -(13 * math.cos(t) - 5 * math.cos(2 * t) - 2 * math.cos(3 * t) - math.cos(4 * t))
        heart_pts.append((h_cx + x * h_scale, h_cy + y * h_scale))
    
    # Outer Ruby Red Heart
    h_draw.polygon(heart_pts, fill=(244, 63, 94, 255))
    
    # Middle Glowing Sunset Amber Layer
    inner_pts = []
    for (px, py) in heart_pts:
        inner_pts.append((h_cx + (px - h_cx) * 0.76, h_cy + (py - h_cy) * 0.76))
    h_draw.polygon(inner_pts, fill=(251, 146, 60, 255))
    
    # Core Radiant Gold Layer
    core_pts = []
    for (px, py) in heart_pts:
        core_pts.append((h_cx + (px - h_cx) * 0.50, h_cy + (py - h_cy) * 0.50))
    h_draw.polygon(core_pts, fill=(254, 240, 138, 255))

    # 3D Specular Glass Glare on Heart (Curved white arc)
    h_draw.ellipse(
        [h_cx - int(20 * scale), h_cy - int(18 * scale), h_cx - int(2 * scale), h_cy - int(2 * scale)],
        fill=(255, 255, 255, 220)
    )
    h_draw.ellipse(
        [h_cx + int(4 * scale), h_cy - int(16 * scale), h_cx + int(14 * scale), h_cy - int(6 * scale)],
        fill=(255, 255, 255, 160)
    )

    # Soft heart shadow
    h_shadow = heart_layer.filter(ImageFilter.GaussianBlur(radius=int(4 * scale)))
    icon = Image.alpha_composite(icon, h_shadow)
    icon = Image.alpha_composite(icon, heart_layer)

    # 5. 3D Porcelain / Pearl Caring Hands (الكفين الحاضنين بتجسيم واقعي ناعم)
    hands_layer = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    hd_draw = ImageDraw.Draw(hands_layer)
    
    # Left Hand Palm & Fingers
    l_palm = [
        (cx - 58 * scale, cy + 12 * scale),
        (cx - 54 * scale, cy + 38 * scale),
        (cx - 30 * scale, cy + 56 * scale),
        (cx, cy + 56 * scale),
        (cx - 22 * scale, cy + 42 * scale),
        (cx - 40 * scale, cy + 32 * scale),
        (cx - 46 * scale, cy + 12 * scale),
    ]
    hd_draw.polygon(l_palm, fill=(255, 255, 255, 255))
    
    # Left Thumb
    l_thumb = [
        (cx - 56 * scale, cy + 14 * scale),
        (cx - 46 * scale, cy + 4 * scale),
        (cx - 34 * scale, cy + 10 * scale),
        (cx - 42 * scale, cy + 22 * scale),
    ]
    hd_draw.polygon(l_thumb, fill=(248, 250, 252, 255))
    
    # Right Hand Palm & Fingers
    r_palm = [
        (cx + 58 * scale, cy + 12 * scale),
        (cx + 54 * scale, cy + 38 * scale),
        (cx + 30 * scale, cy + 56 * scale),
        (cx, cy + 56 * scale),
        (cx + 22 * scale, cy + 42 * scale),
        (cx + 40 * scale, cy + 32 * scale),
        (cx + 46 * scale, cy + 12 * scale),
    ]
    hd_draw.polygon(r_palm, fill=(255, 255, 255, 255))
    
    # Right Thumb
    r_thumb = [
        (cx + 56 * scale, cy + 14 * scale),
        (cx + 46 * scale, cy + 4 * scale),
        (cx + 34 * scale, cy + 10 * scale),
        (cx + 42 * scale, cy + 22 * scale),
    ]
    hd_draw.polygon(r_thumb, fill=(248, 250, 252, 255))

    # Base Join
    base_pts = [
        (cx - 38 * scale, cy + 40 * scale),
        (cx - 20 * scale, cy + 58 * scale),
        (cx + 20 * scale, cy + 58 * scale),
        (cx + 38 * scale, cy + 40 * scale),
        (cx + 20 * scale, cy + 48 * scale),
        (cx - 20 * scale, cy + 48 * scale),
    ]
    hd_draw.polygon(base_pts, fill=(241, 245, 249, 255))

    # Soft Realistic 3D Hand Shading & Shadow
    hands_shadow = hands_layer.filter(ImageFilter.GaussianBlur(radius=int(3.5 * scale)))
    icon = Image.alpha_composite(icon, hands_shadow)
    icon = Image.alpha_composite(icon, hands_layer)

    # 6. Floating Golden Radiant Star & Embers at Apex
    star_layer = Image.new("RGBA", (render_size, render_size), (0, 0, 0, 0))
    st_draw = ImageDraw.Draw(star_layer)
    
    st_cx = cx
    st_cy = int(cy - 48 * scale)
    st_r = int(14 * scale)
    
    # 8-point golden diamond star
    star_pts = []
    for i in range(8):
        angle = i * (math.pi / 4.0)
        r = st_r if (i % 2 == 0) else (st_r * 0.32)
        star_pts.append((st_cx + r * math.cos(angle), st_cy + r * math.sin(angle)))
    st_draw.polygon(star_pts, fill=(251, 191, 36, 255))
    st_draw.ellipse([st_cx - 4*scale, st_cy - 4*scale, st_cx + 4*scale, st_cy + 4*scale], fill=(255, 255, 255, 255))
    
    # Golden Embers / Sparkles around
    embers = [
        (cx - 38 * scale, cy - 28 * scale, 3 * scale),
        (cx + 38 * scale, cy - 26 * scale, 3.5 * scale),
        (cx + 28 * scale, cy - 42 * scale, 2.5 * scale),
        (cx - 26 * scale, cy - 44 * scale, 2.5 * scale),
    ]
    for (ex, ey, er) in embers:
        st_draw.ellipse([ex - er, ey - er, ex + er, ey + er], fill=(253, 230, 138, 220))
        
    star_glow = star_layer.filter(ImageFilter.GaussianBlur(radius=int(3 * scale)))
    icon = Image.alpha_composite(icon, star_glow)
    icon = Image.alpha_composite(icon, star_layer)

    # High quality downsampling
    final_img = icon.resize((size, size), Image.Resampling.LANCZOS)
    return final_img

def export_all():
    project_root = r"c:\Users\Eng.AL-Khder\Desktop\mypro\CharityPlatform.Mobile"
    res_dir = os.path.join(project_root, "android", "app", "src", "main", "res")
    images_dir = os.path.join(project_root, "assets", "images")
    icons_dir = os.path.join(project_root, "assets", "icons")
    os.makedirs(images_dir, exist_ok=True)
    os.makedirs(icons_dir, exist_ok=True)
    
    print("Rendering 1024x1024 3D Photorealistic Luxury Image...")
    master_3d = render_3d_luxury_charity_image(1024)
    
    # Save as high-res in-app image
    image_path = os.path.join(images_dir, "app_logo_3d.png")
    master_3d.save(image_path, "PNG")
    print(f"Saved: {image_path}")
    
    # Save as master icon
    icon_path = os.path.join(icons_dir, "app_icon_1024.png")
    master_3d.save(icon_path, "PNG")
    print(f"Saved: {icon_path}")
    
    # Export to Android Mipmap densities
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
        resized = master_3d.resize((dim, dim), Image.Resampling.LANCZOS)
        resized.save(os.path.join(tdir, "ic_launcher.png"), "PNG")
        resized.save(os.path.join(tdir, "ic_launcher_round.png"), "PNG")
        print(f"Exported {folder}/ic_launcher.png ({dim}x{dim})")

if __name__ == "__main__":
    export_all()
