import math
import random
import pprint
from dataclasses import dataclass
from typing import List, Tuple

@dataclass(frozen=True)
class Location:
    latitude: float
    longitude: float

@dataclass
class Order:
    id: str
    destination_address: str
    restaurant_name: str
    location: Location = None

@dataclass
class DeliveryBatch:
    order_ids: List[str]
    destinations: List[str]

class OrderBatcher:
    def __init__(self, max_batch_size: int = 3, max_distance_km: float = 5.0):
        if max_batch_size < 1:
            raise ValueError("max_batch_size must be at least 1.")
        self.max_batch_size = max_batch_size
        self.max_distance_km = max_distance_km

    def create_batches(self, orders: List[Order]) -> List[DeliveryBatch]:
        if not orders:
            return []

        self._geocode_orders(orders)

        unbatched_orders = list(orders)
        final_batches = []

        while unbatched_orders:
            batch_seed = unbatched_orders.pop(0)
            current_batch_orders = [batch_seed]
            
            candidates = self._find_nearby_candidates(batch_seed, unbatched_orders)
            
            for _, candidate in candidates:
                if len(current_batch_orders) < self.max_batch_size:
                    current_batch_orders.append(candidate)
                    unbatched_orders.remove(candidate)
            
            final_batches.append(
                DeliveryBatch(
                    order_ids=[o.id for o in current_batch_orders],
                    destinations=[o.destination_address for o in current_batch_orders]
                )
            )

        return final_batches

    def _find_nearby_candidates(self, seed_order: Order, other_orders: List[Order]) -> List[Tuple[float, Order]]:
        candidates = []
        for order in other_orders:
            distance = self._calculate_haversine_distance(seed_order.location, order.location)
            if distance <= self.max_distance_km:
                candidates.append((distance, order))
        
        candidates.sort(key=lambda x: x[0])
        return candidates

    def _geocode_orders(self, orders: List[Order]):
        for order in orders:
            if order.location is None:
                order.location = self._get_mock_location(order.destination_address)

    @staticmethod
    def _get_mock_location(address_string: str) -> Location:
        hash_val = hash(address_string)
        lat = 34.0522 + (hash_val % 10000) * 0.0001 - 0.5
        lon = -118.2437 + (hash_val % 10000) * 0.0001 - 0.5
        return Location(latitude=lat, longitude=lon)

    @staticmethod
    def _calculate_haversine_distance(coord1: Location, coord2: Location) -> float:
        R = 6371
        lat1, lon1 = math.radians(coord1.latitude), math.radians(coord1.longitude)
        lat2, lon2 = math.radians(coord2.latitude), math.radians(coord2.longitude)

        dlon = lon2 - lon1
        dlat = lat2 - lat1

        a = math.sin(dlat / 2)**2 + math.cos(lat1) * math.cos(lat2) * math.sin(dlon / 2)**2
        c = 2 * math.atan2(math.sqrt(a), math.sqrt(1 - a))
        distance = R * c
        return distance

def generate_mock_order(order_id: int) -> Order:
    streets = ["Main St", "Oak Ave", "Pine Ln", "Maple Dr", "Cedar Blvd"]
    cities = ["Metropolis", "Gotham", "Star City", "Central City"]
    return Order(
        id=f"ORD-{order_id:03d}",
        restaurant_name=f"Restaurant-{chr(65 + random.randint(0, 4))}",
        destination_address=f"{random.randint(100, 999)} {random.choice(streets)}, {random.choice(cities)}",
    )

if __name__ == "__main__":
    print("--- Running Standalone Delivery Optimization Algorithm ---")
    
    mock_orders = [generate_mock_order(i) for i in range(1, 11)]
    print("\n[INPUT] Generated Mock Orders:")
    pprint.pprint(mock_orders)

    order_batcher = OrderBatcher(max_batch_size=3, max_distance_km=8.0)
    optimized_batches = order_batcher.create_batches(orders=mock_orders)

    print("\n[OUTPUT] Optimized Delivery Batches:")
    pprint.pprint(optimized_batches)

    num_original_deliveries = len(mock_orders)
    num_batched_deliveries = len(optimized_batches)
    reduction = num_original_deliveries - num_batched_deliveries
    reduction_percent = (reduction / num_original_deliveries) * 100 if num_original_deliveries > 0 else 0

    print("\n--- Performance Summary ---")
    print(f"Original number of deliveries: {num_original_deliveries}")
    print(f"Batched number of deliveries:  {num_batched_deliveries}")
    print(f"Reduction in delivery routes:  {reduction} ({reduction_percent:.2f}%)")
    print("--------------------------------")