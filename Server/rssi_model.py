import math

def rssi_to_distance(rssi, tx_power=-59, n=2.7):
    """
    Convert RSSI to estimated distance using
    log-distance path loss model.

    rssi: int (dBm)
    tx_power: RSSI at 1 meter
    n: path loss exponent (environment factor)
    """
    distance = 10 ** ((tx_power - rssi) / (10 * n))
    return round(distance, 2)
