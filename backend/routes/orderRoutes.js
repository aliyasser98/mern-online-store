import express from "express";
import mongoose from "mongoose";
import Order from "../models/orderModel.js";
import Product from "../models/productModel.js";
import { getToken, isAuth, isAdmin } from '../util.js';
const router = express.Router();
router.get("/", isAuth, async (req, res) => {
    const orders = await Order.find({}).populate('user');
    res.send(orders);
});
router.get("/mine",isAuth, async (req, res) => {
    const orders = await Order.find({ user: req.user._id });
    res.send(orders);
});
router.get("/:id", isAuth, async (req, res) => {
  try {
    // Validate if the id is a valid ObjectId
    if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
      return res.status(400).send("Invalid order ID format.");
    }
    
    const order = await Order.findOne({ _id: req.params.id });
    if (order) {
      res.send(order);
    } else {
      res.status(404).send("Order Not Found.")
    }
  } catch (error) {
    console.error('Error fetching order:', error);
    res.status(500).send("Internal server error.");
  }
});

router.delete("/:id", isAuth, isAdmin, async (req, res) => {
  try {
    // Validate if the id is a valid ObjectId
    if (!mongoose.Types.ObjectId.isValid(req.params.id)) {
      return res.status(400).send("Invalid order ID format.");
    }
    
    const order = await Order.findOne({ _id: req.params.id });
    if (order) {
      await Order.deleteOne({ _id: req.params.id }); 
      return res.send({ message: "Order Deleted" });
    } else {
      return res.status(404).send("Order Not Found.")
    }
  } catch (error) {
    console.error('Error deleting order:', error);
    return res.status(500).send("Internal server error.");
  }
});

router.post("/", isAuth, async (req, res) => {
  const newOrder = new Order({
    orderItems: req.body.orderItems,
    user: req.user._id,
    shipping: req.body.shipping,
    payment: req.body.payment,
    itemsPrice: req.body.itemsPrice,
    taxPrice: req.body.taxPrice,
    shippingPrice: req.body.shippingPrice,
    totalPrice: req.body.totalPrice,
  });
  const newOrderCreated = await newOrder.save();
  res.status(201).send({ message: "New Order Created", data: newOrderCreated });
});

router.put("/:id/pay", isAuth, async (req, res) => {
  const order = await Order.findById(req.params.id);
  if (order) {
    order.isPaid = true;
    order.paidAt = Date.now();
    order.payment = {
      paymentMethod: 'paypal',
      paymentResult: {
        payerID: req.body.payerID,
        orderID: req.body.orderID,
        paymentID: req.body.paymentID
      }
    };
    for (const item of order.orderItems) {
      const product = await Product.findById(item.product);
      if (product) {
        product.countInStock -= item.qty;
        if (product.countInStock < 0) {
          product.countInStock = 0;
        }
        await product.save();
      }
    }
    const updatedOrder = await order.save();
    res.send({ message: 'Order Paid.', order: updatedOrder });
  } else {
    res.status(404).send({ message: 'Order not found.' })
  }
});

export default router;