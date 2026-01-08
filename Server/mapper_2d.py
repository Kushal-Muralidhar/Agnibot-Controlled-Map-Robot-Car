import math

def map_to_2d(devices):
    """
    devices: list of dicts containing 'distance'
    returns same list enriched with x, y coordinates
    """

    mapped = []
    count = len(devices)
    angle_step = 360 / count if count > 0 else 0

    for i, device in enumerate(devices):
        angle_deg = i * angle_step
        angle_rad = math.radians(angle_deg)

        x = round(device["distance"] * math.cos(angle_rad), 2)
        y = round(device["distance"] * math.sin(angle_rad), 2)

        mapped.append({
            **device,
            "x": x,
            "y": y
        })

    return mapped
