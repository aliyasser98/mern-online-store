import express from 'express';
import bodyParser from 'body-parser';
import mongoose from 'mongoose';
import path from 'path';
import cors from 'cors';
import config from './config.js';
import userRoutes from './routes/userRoutes.js';
import productRoutes from './routes/productRoutes.js';
import orderRoutes from './routes/orderRoutes.js';
import uploadRoutes from './routes/uploadRoutes.js';
import { fileURLToPath } from 'url';
const __filename = fileURLToPath(import.meta.url);
const __dirname = path.dirname(__filename);


const mongodbUrl = process.env.MONGODB_URL || "mongodb://localhost:27017/amazona";
console.log("Connecting to MongoDB at:", mongodbUrl);
mongoose.connect(mongodbUrl, {
  useNewUrlParser: true,
  useUnifiedTopology: true,}).then(() => {
    console.log("Connected to MongoDB successfully");
  }).catch((error) => 
    console.error("Error connecting to MongoDB:", error.message));
const app = express();
const corsOptions = {
    origin: function (origin, callback) {
        if (!origin) return callback(null, true);
        return callback(null, true);
    },
    credentials: true,
    methods: ['GET', 'POST', 'PUT', 'DELETE', 'OPTIONS'],
    allowedHeaders: ['Content-Type', 'Authorization', 'X-Requested-With'],
};
app.use(cors(corsOptions));
app.use(bodyParser.json());
app.use((req,res,next)=> {
  console.log(`${new Date().toISOString()} - ${req.method} ${req.originalUrl} - Host: ${req.get('host')}`);
    next();
});
app.get('/api/health', (req, res) => {
  res.status(200).json({
    status: "Healthy",
    timestamp: new Date().toISOString(),
    uptime: process.uptime(),
    environment: process.env.NODE_ENV || 'development'
  });
});
app.get('/api/test',(req,res) => {
    res.status(200).json({
        message: "API is working properly",
        host: req.get('host'),
        ip: req.ip,
        headers:{
            'User-Agent': req.get('User-Agent'),
            'X-Forwarded-For': req.get('X-Forwarded-For') || 'N/A',
            'x-real-ip': req.get('x-real-ip') || 'N/A'
        }
    });
});
app.use('/api/users', userRoutes);
app.use('/api/products', productRoutes);
app.use('/api/orders', orderRoutes);
app.use('/api/uploads', uploadRoutes);
// app.get('/api/config/paypal', (req, res) => {
//     res.send(config.PAYPAL_CLIENT_ID);
// });
app.use('/uploads',express.static('uploads'));
//app.use(express.static(path.join(__dirname, '/../frontend/build')));
app.use((error, req, res, next) => {
    console.error("Error handling request:", error);
    res.status(error.status || 500).json({
        message: error.message,
    error: process.env.NODE_ENV === 'production' ? {} : error
    });
});
app.get('/' ,(req, res) => {
    res.sendFile(path.join(__dirname,"index.html"))
})
app.use('/api/*', (req, res) => {
  res.status(404).json({ message: 'API endpoint not found' });
});
// app.get('*', (req, res) => {
//     res.sendFile(path.join(__dirname, '/../frontend/build/index.html'));
// });
app.listen(config.PORT, () => {
    console.log(`Server is running on port ${config.PORT}`);
});