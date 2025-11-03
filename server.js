const express = require('express');
const cors = require('cors');
const bodyParser = require('body-parser');
const axios = require('axios');

const app = express();
const PORT = process.env.PORT || 3000;

// Middleware
app.use(cors());
app.use(bodyParser.json());

// Cashfree API Configuration (read from environment)
const CASHFREE_API_KEY = process.env.CASHFREE_API_KEY;
const CASHFREE_SECRET_KEY = process.env.CASHFREE_SECRET_KEY;
const CASHFREE_BASE_URL = 'https://sandbox.cashfree.com/pg'; // Use 'https://api.cashfree.com/pg' for production

// Create payment session endpoint
app.post('/create-payment-session', async (req, res) => {
  try {
    const { orderId, amount, customerId, customerEmail, customerPhone } = req.body;
    
    console.log('Creating payment session for:', { orderId, amount, customerId, customerEmail, customerPhone });
    
    const payload = {
      order_id: orderId,
      order_amount: parseFloat(amount),
      order_currency: 'INR',
      customer_details: {
        customer_id: customerId,
        customer_email: customerEmail,
        customer_phone: customerPhone,
      },
      order_meta: {
        return_url: 'https://valuebuy.in/payment/return?order_id={order_id}',
      },
    };

    const response = await axios.post(`${CASHFREE_BASE_URL}/orders`, payload, {
      headers: {
        'x-client-id': CASHFREE_API_KEY,
        'x-client-secret': CASHFREE_SECRET_KEY,
        'x-api-version': '2023-08-01',
        'Content-Type': 'application/json',
      },
    });

    console.log('Cashfree response:', response.data);
    
    res.json({
      success: true,
      orderId: response.data.order_id,
      paymentSessionId: response.data.payment_session_id,
      orderStatus: response.data.order_status,
    });
    
  } catch (error) {
    console.error('Error creating payment session:', error.response?.data || error.message);
    res.status(500).json({
      success: false,
      error: error.response?.data || error.message,
    });
  }
});

// Create order endpoint (for testing)
app.post('/api/create-order', async (req, res) => {
  try {
    const { amount, customer_id, customer_email, customer_phone } = req.body;
    
    console.log('Creating order for:', { amount, customer_id, customer_email, customer_phone });
    
    const orderId = `ORDER_${Date.now()}`;
    const sessionId = `SESSION_${Date.now()}`;
    
    // Simulate order creation
    await new Promise(resolve => setTimeout(resolve, 1000));
    
    res.json({
      success: true,
      orderId: orderId,
      paymentSessionId: sessionId,
      amount: amount,
      status: 'CREATED',
    });
    
  } catch (error) {
    console.error('Error creating order:', error);
    res.status(500).json({
      success: false,
      error: error.message,
    });
  }
});

// Verify payment endpoint
app.post('/verify-payment', async (req, res) => {
  try {
    const { orderId } = req.body;
    
    console.log('Verifying payment for order:', orderId);
    
    const response = await axios.get(`${CASHFREE_BASE_URL}/orders/${orderId}`, {
      headers: {
        'x-client-id': CASHFREE_API_KEY,
        'x-client-secret': CASHFREE_SECRET_KEY,
        'x-api-version': '2023-08-01',
      },
    });

    console.log('Payment verification response:', response.data);
    
    res.json({
      success: true,
      orderStatus: response.data.order_status,
      paymentStatus: response.data.payment_status,
      orderAmount: response.data.order_amount,
    });
    
  } catch (error) {
    console.error('Error verifying payment:', error.response?.data || error.message);
    res.status(500).json({
      success: false,
      error: error.response?.data || error.message,
    });
  }
});

// Health check endpoint
app.get('/health', (req, res) => {
  res.json({ status: 'OK', timestamp: new Date().toISOString() });
});

// Start server
app.listen(PORT, () => {
  console.log(`🚀 Payment server running on port ${PORT}`);
  console.log(`📡 Health check: http://localhost:${PORT}/health`);
  console.log(`💳 Payment endpoints:`);
  console.log(`   - POST /create-payment-session`);
  console.log(`   - POST /api/create-order`);
  console.log(`   - POST /verify-payment`);
});

module.exports = app;

