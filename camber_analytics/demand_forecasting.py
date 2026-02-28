
import pandas as pd
import numpy as np
from sklearn.ensemble import RandomForestRegressor
from sklearn.preprocessing import StandardScaler
from sklearn.model_selection import train_test_split
from sklearn.metrics import mean_absolute_error, mean_squared_error
import joblib
import json
import sys
from datetime import datetime, timedelta
import warnings
warnings.filterwarnings('ignore')

class DemandForecaster:
    def __init__(self):
        self.model = RandomForestRegressor(n_estimators=100, random_state=42)
        self.scaler = StandardScaler()
        self.feature_columns = []
        
    def prepare_features(self, df):
        """Prepare features for demand forecasting"""
        # Time-based features
        df['hour'] = pd.to_datetime(df['timestamp']).dt.hour
        df['day_of_week'] = pd.to_datetime(df['timestamp']).dt.dayofweek
        df['month'] = pd.to_datetime(df['timestamp']).dt.month
        df['is_weekend'] = df['day_of_week'].isin([5, 6]).astype(int)
        
        # Lag features
        df['demand_lag_1'] = df['demand'].shift(1)
        df['demand_lag_7'] = df['demand'].shift(7)
        df['demand_lag_30'] = df['demand'].shift(30)
        
        # Rolling averages
        df['demand_ma_7'] = df['demand'].rolling(window=7).mean()
        df['demand_ma_30'] = df['demand'].rolling(window=30).mean()
        
        # Weather impact (if available)
        if 'temperature' in df.columns:
            df['temp_normalized'] = (df['temperature'] - df['temperature'].mean()) / df['temperature'].std()
        
        # Price elasticity
        if 'price' in df.columns:
            df['price_change'] = df['price'].pct_change()
        
        # Promotional effects
        if 'is_promotion' in df.columns:
            df['promo_effect'] = df['is_promotion'].astype(int)
        
        return df.dropna()
    
    def train(self, historical_data):
        """Train the demand forecasting model"""
        df = pd.DataFrame(historical_data)
        df = self.prepare_features(df)
        
        # Define feature columns
        self.feature_columns = [
            'hour', 'day_of_week', 'month', 'is_weekend',
            'demand_lag_1', 'demand_lag_7', 'demand_lag_30',
            'demand_ma_7', 'demand_ma_30'
        ]
        
        # Add optional features if available
        if 'temp_normalized' in df.columns:
            self.feature_columns.append('temp_normalized')
        if 'price_change' in df.columns:
            self.feature_columns.append('price_change')
        if 'promo_effect' in df.columns:
            self.feature_columns.append('promo_effect')
        
        X = df[self.feature_columns]
        y = df['demand']
        
        # Split data
        X_train, X_test, y_train, y_test = train_test_split(
            X, y, test_size=0.2, random_state=42
        )
        
        # Scale features
        X_train_scaled = self.scaler.fit_transform(X_train)
        X_test_scaled = self.scaler.transform(X_test)
        
        # Train model
        self.model.fit(X_train_scaled, y_train)
        
        # Evaluate
        y_pred = self.model.predict(X_test_scaled)
        mae = mean_absolute_error(y_test, y_pred)
        rmse = np.sqrt(mean_squared_error(y_test, y_pred))
        
        return {
            'mae': mae,
            'rmse': rmse,
            'feature_importance': dict(zip(self.feature_columns, self.model.feature_importances_))
        }
    
    def forecast(self, product_id, forecast_days=7):
        """Generate demand forecast for specified days"""
        # Generate future dates
        future_dates = pd.date_range(
            start=datetime.now(),
            periods=forecast_days,
            freq='D'
        )
        
        forecasts = []
        for date in future_dates:
            # Create feature vector for prediction
            features = {
                'hour': 12,  # Assume noon for daily forecast
                'day_of_week': date.dayofweek,
                'month': date.month,
                'is_weekend': 1 if date.dayofweek >= 5 else 0,
                'demand_lag_1': 50,  # Default values - should be replaced with actual
                'demand_lag_7': 45,
                'demand_lag_30': 40,
                'demand_ma_7': 47,
                'demand_ma_30': 42
            }
            
            # Create feature vector
            feature_vector = np.array([features[col] for col in self.feature_columns]).reshape(1, -1)
            feature_vector_scaled = self.scaler.transform(feature_vector)
            
            # Predict
            prediction = self.model.predict(feature_vector_scaled)[0]
            
            forecasts.append({
                'date': date.strftime('%Y-%m-%d'),
                'predicted_demand': max(0, int(prediction)),  # Ensure non-negative
                'confidence_interval': {
                    'lower': max(0, int(prediction * 0.8)),
                    'upper': int(prediction * 1.2)
                }
            })
        
        return {
            'product_id': product_id,
            'forecast_period': f'{forecast_days} days',
            'forecasts': forecasts,
            'total_predicted_demand': sum([f['predicted_demand'] for f in forecasts])
        }

def main():
    """Main function to run demand forecasting"""
    try:
        # Read input data from command line arguments or stdin
        if len(sys.argv) > 1:
            input_data = json.loads(sys.argv[1])
        else:
            input_data = json.loads(sys.stdin.read())
        
        historical_data = input_data.get('historical_data', [])
        product_id = input_data.get('product_id', 'unknown')
        forecast_days = input_data.get('forecast_days', 7)
        
        # Initialize forecaster
        forecaster = DemandForecaster()
        
        # Train model if historical data is provided
        if historical_data:
            training_results = forecaster.train(historical_data)
            print(f"Model trained successfully. MAE: {training_results['mae']:.2f}")
        
        # Generate forecast
        forecast_results = forecaster.forecast(product_id, forecast_days)
        
        # Output results
        output = {
            'status': 'success',
            'timestamp': datetime.now().isoformat(),
            'results': forecast_results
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
