
import numpy as np
import json
import sys
from datetime import datetime
from scipy.spatial.distance import pdist, squareform
from scipy.optimize import minimize
import math

class RouteOptimizer:
    def __init__(self):
        self.earth_radius = 6371  # Earth radius in kilometers
        
    def haversine_distance(self, lat1, lon1, lat2, lon2):
        """Calculate the great circle distance between two points on earth"""
        # Convert decimal degrees to radians
        lat1, lon1, lat2, lon2 = map(math.radians, [lat1, lon1, lat2, lon2])
        
        # Haversine formula
        dlat = lat2 - lat1
        dlon = lon2 - lon1
        a = math.sin(dlat/2)**2 + math.cos(lat1) * math.cos(lat2) * math.sin(dlon/2)**2
        c = 2 * math.asin(math.sqrt(a))
        
        return self.earth_radius * c
    
    def create_distance_matrix(self, locations):
        """Create distance matrix for all locations"""
        n = len(locations)
        distance_matrix = np.zeros((n, n))
        
        for i in range(n):
            for j in range(n):
                if i != j:
                    distance_matrix[i][j] = self.haversine_distance(
                        locations[i]['lat'], locations[i]['lon'],
                        locations[j]['lat'], locations[j]['lon']
                    )
        
        return distance_matrix
    
    def nearest_neighbor_tsp(self, distance_matrix, start_idx=0):
        """Solve TSP using nearest neighbor heuristic"""
        n = len(distance_matrix)
        unvisited = set(range(n))
        unvisited.remove(start_idx)
        
        current = start_idx
        route = [current]
        total_distance = 0
        
        while unvisited:
            nearest = min(unvisited, key=lambda x: distance_matrix[current][x])
            total_distance += distance_matrix[current][nearest]
            current = nearest
            route.append(current)
            unvisited.remove(current)
        
        # Return to start
        total_distance += distance_matrix[current][start_idx]
        route.append(start_idx)
        
        return route, total_distance
    
    def two_opt_improvement(self, route, distance_matrix):
        """Improve route using 2-opt local search"""
        best_route = route[:]
        best_distance = self.calculate_route_distance(best_route, distance_matrix)
        improved = True
        
        while improved:
            improved = False
            for i in range(1, len(route) - 2):
                for j in range(i + 1, len(route)):
                    if j - i == 1: continue  # Skip adjacent edges
                    
                    # Create new route by reversing the segment between i and j
                    new_route = route[:i] + route[i:j][::-1] + route[j:]
                    new_distance = self.calculate_route_distance(new_route, distance_matrix)
                    
                    if new_distance < best_distance:
                        best_route = new_route
                        best_distance = new_distance
                        route = new_route
                        improved = True
                        break
                if improved:
                    break
        
        return best_route, best_distance
    
    def calculate_route_distance(self, route, distance_matrix):
        """Calculate total distance for a given route"""
        total_distance = 0
        for i in range(len(route) - 1):
            total_distance += distance_matrix[route[i]][route[i + 1]]
        return total_distance
    
    def estimate_delivery_time(self, distance_km, avg_speed_kmh=30):
        """Estimate delivery time based on distance"""
        # Add buffer time for stops (5 minutes per stop)
        travel_time = (distance_km / avg_speed_kmh) * 60  # Convert to minutes
        stop_time = 5  # 5 minutes per delivery stop
        return travel_time + stop_time
    
    def optimize_route(self, warehouse_location, delivery_points):
        """Optimize delivery route starting and ending at warehouse"""
        # Combine warehouse and delivery points
        all_locations = [warehouse_location] + delivery_points
        
        # Create distance matrix
        distance_matrix = self.create_distance_matrix(all_locations)
        
        # Solve TSP starting from warehouse (index 0)
        initial_route, initial_distance = self.nearest_neighbor_tsp(distance_matrix, 0)
        
        # Improve with 2-opt
        optimized_route, optimized_distance = self.two_opt_improvement(
            initial_route, distance_matrix
        )
        
        # Create detailed route information
        route_details = []
        total_time = 0
        
        for i, location_idx in enumerate(optimized_route[:-1]):  # Exclude the return to start
            location = all_locations[location_idx]
            
            if i == 0:
                # Starting point (warehouse)
                route_details.append({
                    'stop_number': i + 1,
                    'location_type': 'warehouse',
                    'address': location.get('address', 'Warehouse'),
                    'lat': location['lat'],
                    'lon': location['lon'],
                    'arrival_time': 0,
                    'distance_from_previous': 0,
                    'estimated_time_at_stop': 0
                })
            else:
                # Delivery point
                prev_idx = optimized_route[i - 1]
                distance_from_prev = distance_matrix[prev_idx][location_idx]
                travel_time = self.estimate_delivery_time(distance_from_prev)
                total_time += travel_time
                
                route_details.append({
                    'stop_number': i + 1,
                    'location_type': 'delivery',
                    'address': location.get('address', f'Delivery Point {i}'),
                    'lat': location['lat'],
                    'lon': location['lon'],
                    'arrival_time': total_time,
                    'distance_from_previous': round(distance_from_prev, 2),
                    'estimated_time_at_stop': 5  # 5 minutes per delivery
                })
                total_time += 5  # Add stop time
        
        # Add return to warehouse
        last_delivery_idx = optimized_route[-2]
        return_distance = distance_matrix[last_delivery_idx][0]
        return_time = self.estimate_delivery_time(return_distance)
        total_time += return_time
        
        route_details.append({
            'stop_number': len(route_details) + 1,
            'location_type': 'warehouse_return',
            'address': warehouse_location.get('address', 'Warehouse'),
            'lat': warehouse_location['lat'],
            'lon': warehouse_location['lon'],
            'arrival_time': total_time,
            'distance_from_previous': round(return_distance, 2),
            'estimated_time_at_stop': 0
        })
        
        return {
            'optimized_route': route_details,
            'total_distance_km': round(optimized_distance, 2),
            'total_time_minutes': round(total_time, 0),
            'number_of_stops': len(delivery_points),
            'optimization_savings': {
                'distance_saved_km': round(initial_distance - optimized_distance, 2),
                'time_saved_minutes': round((initial_distance - optimized_distance) / 30 * 60, 0)
            }
        }

def main():
    """Main function to run route optimization"""
    try:
        # Read input data
        if len(sys.argv) > 1:
            input_data = json.loads(sys.argv[1])
        else:
            input_data = json.loads(sys.stdin.read())
        
        warehouse_location = input_data.get('warehouse_location', {})
        delivery_points = input_data.get('delivery_points', [])
        
        if not warehouse_location or not delivery_points:
            raise ValueError("Warehouse location and delivery points are required")
        
        # Initialize optimizer
        optimizer = RouteOptimizer()
        
        # Optimize route
        optimization_results = optimizer.optimize_route(warehouse_location, delivery_points)
        
        # Output results
        output = {
            'status': 'success',
            'timestamp': datetime.now().isoformat(),
            'results': optimization_results
        }
        
        print(json.dumps(output, indent=2))
        
    except Exception as e:
        error_output = {
            'status': 'error',
            'timestamp': datetime.now().isoformat(),
            'error': str(e)
        }
        print(json.dumps(error_output, indent=2))
        sys.exit(1)

if __name__ == "__main__":
    main()
