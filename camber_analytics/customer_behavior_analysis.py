
import pandas as pd
import numpy as np
from sklearn.cluster import KMeans
from sklearn.preprocessing import StandardScaler
from sklearn.decomposition import PCA
import json
import sys
from datetime import datetime, timedelta
import warnings
warnings.filterwarnings('ignore')

class CustomerBehaviorAnalyzer:
    def __init__(self):
        self.scaler = StandardScaler()
        self.kmeans = KMeans(n_clusters=5, random_state=42)
        self.pca = PCA(n_components=2)
        
    def calculate_rfm_metrics(self, purchase_data):
        """Calculate RFM (Recency, Frequency, Monetary) metrics"""
        df = pd.DataFrame(purchase_data)
        df['order_date'] = pd.to_datetime(df['order_date'])
        
        # Calculate metrics for each customer
        current_date = datetime.now()
        
        rfm_metrics = df.groupby('user_id').agg({
            'order_date': lambda x: (current_date - x.max()).days,  # Recency
            'order_id': 'count',  # Frequency
            'total_amount': 'sum'  # Monetary
        }).reset_index()
        
        rfm_metrics.columns = ['user_id', 'recency', 'frequency', 'monetary']
        
        # Calculate RFM scores (1-5 scale)
        rfm_metrics['recency_score'] = pd.qcut(rfm_metrics['recency'], 5, labels=[5,4,3,2,1])
        rfm_metrics['frequency_score'] = pd.qcut(rfm_metrics['frequency'].rank(method='first'), 5, labels=[1,2,3,4,5])
        rfm_metrics['monetary_score'] = pd.qcut(rfm_metrics['monetary'], 5, labels=[1,2,3,4,5])
        
        # Convert to numeric
        rfm_metrics['recency_score'] = rfm_metrics['recency_score'].astype(int)
        rfm_metrics['frequency_score'] = rfm_metrics['frequency_score'].astype(int)
        rfm_metrics['monetary_score'] = rfm_metrics['monetary_score'].astype(int)
        
        # Calculate RFM score
        rfm_metrics['rfm_score'] = (
            rfm_metrics['recency_score'].astype(str) +
            rfm_metrics['frequency_score'].astype(str) +
            rfm_metrics['monetary_score'].astype(str)
        )
        
        return rfm_metrics
    
    def segment_customers(self, rfm_metrics):
        """Segment customers based on RFM scores"""
        def categorize_customer(row):
            if row['rfm_score'] in ['555', '554', '544', '545', '454', '455', '445']:
                return 'Champions'
            elif row['rfm_score'] in ['543', '444', '435', '355', '354', '345', '344', '335']:
                return 'Loyal Customers'
            elif row['rfm_score'] in ['512', '511', '422', '421', '412', '411', '311']:
                return 'Potential Loyalists'
            elif row['rfm_score'] in ['533', '532', '531', '523', '522', '521', '515', '514', '513', '425', '424', '413', '414', '415', '315', '314', '313']:
                return 'New Customers'
            elif row['rfm_score'] in ['155', '154', '144', '214', '215', '115', '114']:
                return 'Promising'
            elif row['rfm_score'] in ['255', '254', '245', '244', '253', '252', '243', '242', '235', '234', '225', '224', '153', '152', '145', '143', '142', '135', '134', '125', '124']:
                return 'Need Attention'
            elif row['rfm_score'] in ['155', '154', '144', '214', '215', '115', '114']:
                return 'About to Sleep'
            elif row['rfm_score'] in ['331', '321', '231', '241', '251']:
                return 'At Risk'
            elif row['rfm_score'] in ['155', '154', '144', '214', '215', '115', '114']:
                return 'Cannot Lose Them'
            elif row['rfm_score'] in ['332', '322', '231', '241', '251', '233', '232', '223', '222', '132', '123']:
                return 'Hibernating'
            else:
                return 'Lost'
        
        rfm_metrics['customer_segment'] = rfm_metrics.apply(categorize_customer, axis=1)
        return rfm_metrics
    
    def analyze_purchase_patterns(self, purchase_data):
        """Analyze customer purchase patterns"""
        df = pd.DataFrame(purchase_data)
        df['order_date'] = pd.to_datetime(df['order_date'])
        df['hour'] = df['order_date'].dt.hour
        df['day_of_week'] = df['order_date'].dt.dayofweek
        df['month'] = df['order_date'].dt.month
        
        patterns = {
            'peak_hours': df['hour'].value_counts().head(3).to_dict(),
            'peak_days': df['day_of_week'].value_counts().to_dict(),
            'seasonal_trends': df['month'].value_counts().to_dict(),
            'average_order_value': df['total_amount'].mean(),
            'average_items_per_order': df.get('item_count', pd.Series([1] * len(df))).mean()
        }
        
        return patterns
    
    def predict_churn_risk(self, rfm_metrics):
        """Predict customer churn risk based on RFM metrics"""
        # Define churn risk based on recency and frequency
        def calculate_churn_risk(row):
            if row['recency'] > 90 and row['frequency'] <= 2:
                return 'High'
            elif row['recency'] > 60 and row['frequency'] <= 3:
                return 'Medium'
            elif row['recency'] > 30 and row['frequency'] <= 5:
                return 'Low'
            else:
                return 'Very Low'
        
        rfm_metrics['churn_risk'] = rfm_metrics.apply(calculate_churn_risk, axis=1)
        
        churn_distribution = rfm_metrics['churn_risk'].value_counts().to_dict()
        
        return churn_distribution
    
    def generate_recommendations(self, user_id, rfm_metrics, purchase_data):
        """Generate personalized recommendations for a specific user"""
        user_data = rfm_metrics[rfm_metrics['user_id'] == user_id]
        
        if user_data.empty:
            return {'error': 'User not found'}
        
        user_segment = user_data['customer_segment'].iloc[0]
        churn_risk = user_data['churn_risk'].iloc[0]
        
        # Generate recommendations based on segment
        recommendations = {
            'Champions': [
                'Offer exclusive early access to new products',
                'Invite to VIP loyalty program',
                'Request reviews and referrals',
                'Provide premium customer support'
            ],
            'Loyal Customers': [
                'Offer loyalty rewards and points',
                'Send personalized product recommendations',
                'Provide special discounts on favorite categories',
                'Invite to beta test new features'
            ],
            'Potential Loyalists': [
                'Offer membership or loyalty program',
                'Send targeted promotions',
                'Recommend complementary products',
                'Provide excellent customer service'
            ],
            'New Customers': [
                'Send welcome series with tips and tutorials',
                'Offer first-time buyer discounts',
                'Recommend popular products',
                'Provide onboarding support'
            ],
            'At Risk': [
                'Send win-back campaigns',
                'Offer significant discounts',
                'Conduct satisfaction surveys',
                'Provide personalized customer service'
            ],
            'Lost': [
                'Send reactivation campaigns',
                'Offer deep discounts or free shipping',
                'Survey for feedback on why they left',
                'Showcase new products or improvements'
            ]
        }
        
        return {
            'user_id': user_id,
            'segment': user_segment,
            'churn_risk': churn_risk,
            'recommendations': recommendations.get(user_segment, ['Contact customer service for personalized assistance'])
        }
    
    def analyze_customer_behavior(self, user_id, purchase_history):
        """Main analysis function"""
        # Calculate RFM metrics
        rfm_metrics = self.calculate_rfm_metrics(purchase_history)
        
        # Segment customers
        rfm_with_segments = self.segment_customers(rfm_metrics)
        
        # Analyze purchase patterns
        purchase_patterns = self.analyze_purchase_patterns(purchase_history)
        
        # Predict churn risk
        churn_distribution = self.predict_churn_risk(rfm_with_segments)
        
        # Generate recommendations for specific user
        user_recommendations = self.generate_recommendations(user_id, rfm_with_segments, purchase_history)
        
        # Customer segment distribution
        segment_distribution = rfm_with_segments['customer_segment'].value_counts().to_dict()
        
        return {
            'user_analysis': user_recommendations,
            'purchase_patterns': purchase_patterns,
            'segment_distribution': segment_distribution,
            'churn_risk_distribution': churn_distribution,
            'total_customers_analyzed': len(rfm_with_segments)
        }

def main():
    """Main function to run customer behavior analysis"""
    try:
        # Read input data
        if len(sys.argv) > 1:
            input_data = json.loads(sys.argv[1])
        else:
            input_data = json.loads(sys.stdin.read())
        
        user_id = input_data.get('user_id')
        purchase_history = input_data.get('purchase_history', [])
        
        if not user_id or not purchase_history:
            raise ValueError("User ID and purchase history are required")
        
        # Initialize analyzer
        analyzer = CustomerBehaviorAnalyzer()
        
        # Analyze customer behavior
        analysis_results = analyzer.analyze_customer_behavior(user_id, purchase_history)
        
        # Output results
        output = {
            'status': 'success',
            'timestamp': datetime.now().isoformat(),
            'results': analysis_results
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
