from flask import Flask, request, jsonify
from flask_cors import CORS
import random

def get_mock_location(address_string):
    hash_val = hash(address_string)
    lat = 34.0522 + (hash_val % 1000) * 0.0001
    lon = -118.2437 + (hash_val % 1000) * 0.0001
    return (lat, lon)

def calculate_distance(coord1, coord2):
    return ((coord1[0] - coord2[0])**2 + (coord1[1] - coord2[1])**2)**0.5

def batch_orders_algorithm(orders, max_batch_size=3, max_distance_threshold=0.05):
    if not orders:
        return []
    for order in orders:
        order['location'] = get_mock_location(order['destination'])

    batches = []
    unbatched_orders = list(orders)

    while unbatched_orders:
        current_batch = [unbatched_orders.pop(0)]
        for i in range(len(unbatched_orders) - 1, -1, -1):
            if len(current_batch) >= max_batch_size:
                break
            
            candidate_order = unbatched_orders[i]
            distance = calculate_distance(current_batch[0]['location'], candidate_order['location'])
            if distance < max_distance_threshold:
                current_batch.append(unbatched_orders.pop(i))
        batch_ids = [order['id'] for order in current_batch]
        batches.append(batch_ids)

    return batches
app = Flask(__name__)
CORS(app)
@app.route('/')
def index():
    return "Food Delivery Optimization Backend is running."

@app.route('/optimize', methods=['POST'])
def optimize_deliveries():
    data = request.get_json()
    if not data or 'orders' not in data:
        return jsonify({"error": "Invalid input. 'orders' key is required."}), 400
    orders = data['orders']
    try:
        optimized_batches = batch_orders_algorithm(orders)
        original_cost = len(orders) * 5.0
        new_cost = len(optimized_batches) * 6.5 
        cost_reduction_percent = ((original_cost - new_cost) / original_cost) * 100 if original_cost > 0 else 0
        
        return jsonify({
            "message": "Optimization successful",
            "batches": optimized_batches,
            "estimated_cost_reduction": f"{cost_reduction_percent:.2f}%"
        })
    except Exception as e:
        return jsonify({"error": f"An error occurred during optimization: {str(e)}"}), 500

if __name__ == '__main__':
    app.run(debug=True)
