import React, { useEffect } from 'react';
import { Link } from 'react-router-dom';
import { useSelector, useDispatch } from 'react-redux';
import { listOrders, deleteOrder } from '../actions/orderActions.js';

function OrdersScreen() {
  const dispatch = useDispatch();

  const orderList = useSelector(state => state.orderList);
  const { loading, orders, error } = orderList;

  const orderDelete = useSelector(state => state.orderDelete);
  const { success: successDelete } = orderDelete;

  useEffect(() => {
    dispatch(listOrders());
  }, [dispatch, successDelete]);

  const deleteHandler = (orderId) => {
    if (window.confirm('Are you sure you want to delete this order?')) {
      dispatch(deleteOrder(orderId));
    }
  };

  return (
    <div className="content content-margined">
      <div className="order-header">
        <h3>Orders</h3>
      </div>

      {loading ? (
        <div>Loading...</div>
      ) : error ? (
        <div className="error">{error}</div>
      ) : orders.length === 0 ? (
        <div>No orders found.</div>
      ) : (
        <div className="order-list">
          <table className="table">
            <thead>
              <tr>
                <th>ID</th>
                <th>DATE</th>
                <th>TOTAL</th>
                <th>USER</th>
                <th>PAID</th>
                <th>PAID AT</th>
                <th>DELIVERED</th>
                <th>DELIVERED AT</th>
                <th>ACTIONS</th>
              </tr>
            </thead>
            <tbody>
              {orders.map(order => (
                <tr key={order._id}>
                  <td>{order._id}</td>
                  <td>{new Date(order.createdAt).toLocaleDateString()}</td>
                  <td>${order.totalPrice.toFixed(2)}</td>
                  <td>{order.user?.name}</td>
                  <td>{order.isPaid ? 'Yes' : 'No'}</td>
                  <td>{order.paidAt ? new Date(order.paidAt).toLocaleDateString() : '-'}</td>
                  <td>{order.isDelivered ? 'Yes' : 'No'}</td>
                  <td>{order.deliveredAt ? new Date(order.deliveredAt).toLocaleDateString() : '-'}</td>
                  <td>
                    <Link to={`/order/${order._id}`} className="button secondary">
                      Details
                    </Link>
                    {' '}
                    <button
                      type="button"
                      onClick={() => deleteHandler(order._id)}
                      className="button secondary"
                    >
                      Delete
                    </button>
                  </td>
                </tr>
              ))}
            </tbody>
          </table>
        </div>
      )}
    </div>
  );
}

export default OrdersScreen;
